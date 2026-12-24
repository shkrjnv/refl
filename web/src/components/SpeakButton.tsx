import { useEffect, useRef, useState } from "react";

import { useTranslation } from "../i18n";
import { StudioIcon } from "./StudioIcons";

export interface SpeakButtonProps {
  /** Path under /audio/ without the extension; no button without it. */
  audioKey: string | null | undefined;
  word: string;
}

/**
 * Says a word aloud. The file is fetched whole and not streamed: an audio
 * element asks for ranges, and the service worker cannot keep a partial
 * answer for offline use.
 */
export function SpeakButton({ audioKey, word }: SpeakButtonProps) {
  const { t } = useTranslation();
  const [failed, setFailed] = useState(false);
  const audio = useRef<HTMLAudioElement | null>(null);
  const url = useRef<string | null>(null);

  const drop = () => {
    audio.current?.pause();
    audio.current = null;
    if (url.current) {
      URL.revokeObjectURL(url.current);
      url.current = null;
    }
  };
  useEffect(() => {
    setFailed(false);
    return drop;
  }, [audioKey]);

  if (!audioKey) {
    return null;
  }

  const play = async () => {
    setFailed(false);
    try {
      if (!audio.current) {
        const response = await fetch(`/audio/${audioKey}.mp3`);
        const type = response.headers.get("content-type") ?? "";
        if (!response.ok || type.includes("html")) {
          throw new Error(`audio ${audioKey}: ${response.status}`);
        }
        drop();
        url.current = URL.createObjectURL(await response.blob());
        audio.current = new Audio(url.current);
      }
      audio.current.currentTime = 0;
      await audio.current.play();
    } catch (error) {
      // A second tap interrupts the first: not a failure.
      if (!(error instanceof DOMException && error.name === "AbortError")) {
        setFailed(true);
      }
    }
  };

  return (
    <span className="speak">
      <button
        type="button"
        className="speak-button"
        aria-label={t("word-speak", { word })}
        onClick={() => void play()}
      >
        <StudioIcon name="speaker" size={20} />
      </button>
      {failed ? (
        <small role="status" className="speak-failed">
          {t("word-speak-failed")}
        </small>
      ) : null}
    </span>
  );
}
