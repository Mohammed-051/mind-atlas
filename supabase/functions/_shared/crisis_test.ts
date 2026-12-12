import { assertEquals } from "https://deno.land/std@0.177.0/testing/asserts.ts";
import { containsCrisisPhrase, normalizeForCrisis } from "./crisis.ts";

const cases: { input: string; expected: boolean }[] = JSON.parse(
  Deno.readTextFileSync(new URL("./crisis_cases.json", import.meta.url)),
);

for (const [i, c] of cases.entries()) {
  Deno.test(`shared case ${i}: ${JSON.stringify(c.input)} -> ${c.expected}`, () => {
    assertEquals(containsCrisisPhrase(c.input), c.expected);
  });
}

Deno.test("non-Latin text normalises to nothing and never matches", () => {
  assertEquals(normalizeForCrisis("死にたい"), "");
  assertEquals(containsCrisisPhrase("死にたい"), false);
});
