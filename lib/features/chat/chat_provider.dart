import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/message.dart';
import '../../core/providers/error_reporter.dart';
import '../../core/providers/supabase_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/safety/crisis_phrases.dart';
import '../../core/storage/local_settings.dart';

// Re-export so chat_screen.dart can use ChatMessage
export '../../core/models/message.dart';

// ═══════════════════════════════════════════════════════════════════════════
// Chat State
// ═══════════════════════════════════════════════════════════════════════════

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? sessionId;
  final String? error;
  final bool isLocked;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.sessionId,
    this.error,
    this.isLocked = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? sessionId,
    String? error,
    bool? isLocked,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      sessionId: sessionId ?? this.sessionId,
      error: clearError ? null : (error ?? this.error),
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Chat Notifier — Supabase + Edge Function Integration
// ═══════════════════════════════════════════════════════════════════════════

/// Outcome of [ChatNotifier.sendMessage].
enum SendResult { sent, crisis, ignored }

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;
  late final Future<void> _lockReady;

  ChatNotifier(this._ref) : super(const ChatState()) {
    _lockReady = _loadLock();
  }

  // ── Crisis Detection and Lock ──────────────────────────────────────────

  /// Kept for existing callers; delegates to the shared phrase matcher.
  bool containsCrisisKeyword(String text) => containsCrisisPhrase(text);

  LocalSettings get _settings => _ref.read(localSettingsProvider);

  /// Locks only: the lock is removed solely by [unlockChat]. A read error
  /// fails closed (locked) and tries to make the stored state match.
  Future<void> _loadLock() async {
    try {
      final v = await _settings.read(crisisLockKey);
      if (v != null && v.isNotEmpty && mounted) {
        state = state.copyWith(isLocked: true);
      }
    } catch (e, st) {
      if (mounted) state = state.copyWith(isLocked: true);
      ErrorReporter.captureException(e, stackTrace: st, context: 'chat.loadLock');
      await _persistLock();
    }
  }

  Future<void> _persistLock() async {
    try {
      await _settings.write(crisisLockKey, DateTime.now().toIso8601String());
    } catch (e, st) {
      ErrorReporter.captureException(e, stackTrace: st, context: 'chat.lockWrite');
    }
  }

  /// Lock chat (crisis protocol): in-memory first, then the device store.
  /// Never throws; a failed write keeps the in-memory lock.
  Future<void> lockChat() {
    state = state.copyWith(isLocked: true);
    return _persistLock();
  }

  /// Re-read the stored lock (tab select, app resume). Can only lock, never unlock.
  Future<void> refreshLock() => _loadLock();

  /// Remove the lock. Only the emergency screen calls this, after confirmation.
  /// Returns false and keeps the lock if the delete fails.
  Future<bool> unlockChat() async {
    await _lockReady;
    try {
      await _settings.delete(crisisLockKey);
      if (mounted) state = state.copyWith(isLocked: false);
      return true;
    } catch (e, st) {
      ErrorReporter.captureException(e, stackTrace: st, context: 'chat.unlock');
      return false;
    }
  }

  // ── Session Management ─────────────────────────────────────────────────

  /// Fetch or create a chat session for the current user.
  Future<String> _ensureSession() async {
    // Return existing session if available
    if (state.sessionId != null) return state.sessionId!;

    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Try to find today's active session
    final today = DateTime.now();
    final startOfDay = DateTime(
      today.year,
      today.month,
      today.day,
    ).toIso8601String();

    final existing = await client
        .from('chat_sessions')
        .select('id')
        .eq('user_id', userId)
        .eq('is_active', true)
        .gte('created_at', startOfDay)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (existing != null) {
      final sessionId = existing['id'] as String;
      state = state.copyWith(sessionId: sessionId);

      // Load existing messages for this session
      await _loadSessionMessages(sessionId);
      return sessionId;
    }

    // Create a new session
    final newSession = await client
        .from('chat_sessions')
        .insert({
          'user_id': userId,
          'title': 'Session ${today.month}/${today.day}',
          'is_active': true,
        })
        .select('id')
        .single();

    final sessionId = newSession['id'] as String;
    state = state.copyWith(sessionId: sessionId);
    return sessionId;
  }

  /// Load persisted messages for a given session.
  Future<void> _loadSessionMessages(String sessionId) async {
    final client = _ref.read(supabaseClientProvider);

    final rows = await client
        .from('messages')
        .select()
        .eq('session_id', sessionId)
        .order('created_at', ascending: true)
        .limit(100);

    final messages = (rows as List)
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();

    state = state.copyWith(messages: messages);
  }

  /// Initialize the chat — call this when the chat screen mounts.
  Future<void> initializeChat() async {
    if (state.sessionId != null) return; // Already initialized

    final client = _ref.read(supabaseClientProvider);
    final currentUser = client.auth.currentUser;
    if (currentUser == null) {
      final isGuest = _ref.read(guestModeProvider);
      state = state.copyWith(
        isLoading: false,
        error: isGuest
            ? 'Chat is unavailable in guest mode. Please sign in.'
            : 'Please sign in to chat.',
      );
      return;
    }

    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await _ensureSession();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      if (kDebugMode) debugPrint('Chat init error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Unable to start chat session.',
      );
    }
  }

  // ── Send Message ───────────────────────────────────────────────────────

  /// Send a message to the AI via the Edge Function.
  ///
  /// Flow:
  ///   1. Optimistically add user message to UI
  ///   2. Invoke Edge Function with message history
  ///   3. Parse AI response and update UI
  ///   4. Messages are persisted server-side by the Edge Function
  ///
  /// The crisis check runs first, before the loading guard, the auth check and
  /// any network call, for typed text and chips alike.
  Future<SendResult> sendMessage(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return SendResult.ignored;

    await _lockReady;
    if (state.isLocked) return SendResult.ignored;

    if (containsCrisisPhrase(trimmed)) {
      await lockChat();
      return SendResult.crisis;
    }

    if (state.isLoading) return SendResult.ignored;

    final client = _ref.read(supabaseClientProvider);
    final session = client.auth.currentSession;
    final currentUser = client.auth.currentUser;

    if (session == null || currentUser == null) {
      state = state.copyWith(error: 'Please sign in to chat.');
      return SendResult.ignored;
    }

    // Ensure we have a session ID
    String sessionId;
    try {
      sessionId = await _ensureSession();
    } catch (e) {
      state = state.copyWith(error: 'Unable to create chat session.');
      return SendResult.ignored;
    }

    // 1. Optimistically add user message
    final userMsg = ChatMessage.local(role: 'user', content: trimmed);
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      clearError: true,
    );

    try {
      // 2. Build message history for the API (last 20 messages)
      final history = state.messages
          .where((m) => m.role != 'system')
          .toList()
          .reversed
          .take(20)
          .toList()
          .reversed
          .map((m) => m.toApiPayload())
          .toList();

      // 3. Invoke the Edge Function via Supabase client
      final response = await client.functions.invoke(
        'ai_proxy',
        body: {'messages': history, 'sessionId': sessionId},
      );

      // 4. Parse response
      final data = response.data is String
          ? jsonDecode(response.data as String) as Map<String, dynamic>
          : response.data as Map<String, dynamic>;

      // Server-side crisis check: lock and let the screen open /emergency.
      // The `message` field is never shown as chat text; the optimistic user
      // message is dropped because the server did not persist it either.
      if (data['crisis'] == true) {
        state = state.copyWith(
          messages: state.messages.where((m) => m != userMsg).toList(),
          isLoading: false,
        );
        await lockChat();
        return SendResult.crisis;
      }

      final aiContent =
          (data['message'] as String?) ??
          'I\'m here for you. Could you tell me more?';

      final aiMsg = ChatMessage.local(role: 'assistant', content: aiContent);

      state = state.copyWith(
        messages: [...state.messages, aiMsg],
        isLoading: false,
      );
    } on FunctionException catch (e, st) {
      ErrorReporter.captureException(
        e,
        stackTrace: st,
        context: 'chat.edgeFunction',
        extras: {'status': e.status},
      );
      state = state.copyWith(
        isLoading: false,
        error: _friendlyFunctionError(e),
      );
    } catch (e, st) {
      ErrorReporter.captureException(
        e,
        stackTrace: st,
        context: 'chat.sendMessage',
      );
      state = state.copyWith(
        isLoading: false,
        error: 'Connection error. Please check your internet.',
      );
    }
    return SendResult.sent;
  }

  // ── Utilities ──────────────────────────────────────────────────────────

  /// Map FunctionException to user-friendly messages.
  String _friendlyFunctionError(FunctionException e) {
    final status = e.status;
    if (status == 401) return 'Session expired. Please sign in again.';
    if (status == 429) return 'Too many requests. Please wait a moment.';
    if (status == 502) return 'AI service is temporarily unavailable.';
    return 'Something went wrong. Please try again.';
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Provider
// ═══════════════════════════════════════════════════════════════════════════

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});
