import { splitAtWord } from "../prototype/wordExamples";

/** An example sentence with the word itself in bold. */
export function WordSentence({ text, forms }: { text: string; forms: string[] }) {
  const parts = splitAtWord(text, forms);
  return (
    <p className="vocab-example" lang="en">
      {parts ? (
        <>
          {parts[0]}
          <strong>{parts[1]}</strong>
          {parts[2]}
        </>
      ) : (
        text
      )}
    </p>
  );
}
