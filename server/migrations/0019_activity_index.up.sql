-- Pilot regularity (docs/11, «Критерии успеха — до запуска»): the periodic
-- aggregate reads answers over the last 28 Tashkent days. The partial index
-- keeps that scan on answer events and off the rest of the log.
CREATE INDEX events_answers_client_ts ON events (client_ts) WHERE event_type = 'answer';
