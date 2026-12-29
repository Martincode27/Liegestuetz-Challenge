# Liegestütz-Challenge 2027

Eine Webseite, die Liegestütze in Videos zählt. Die Bewegungserkennung (MediaPipe Pose) läuft
komplett im Browser. Videos werden nicht hochgeladen.

**Link:** https://martincode27.github.io/Liegestuetz-Challenge/

## Regeln

- Am **1. Januar 2027** wird 1 Liegestütz gemacht, am 2. Januar 2, und so weiter bis 365 am 31. Dezember.
  Insgesamt sind das **66.795** Liegestütze.
- Ein Tag zählt **bis 23:59 Uhr**.
- **Vorarbeiten oder nachholen ist nicht erlaubt.**
- Es zählen nur **ganze Liegestütze**, halbe nicht.
- Jeder hat **14 Joker** im Jahr, frei einsetzbar (z. B. bei Krankheit). Ein Joker deckt einen ganzen Tag ab.
- Wer einen Tag verpasst und keinen Joker mehr hat, hat verloren und **gibt ein Essen aus**.

## Stand

Video aufnehmen, Anzahl ist aufs Tagesziel voreingestellt. Daten und Videos liegen in Supabase (Projekt liegestuetz-challenge, Schema in supabase.sql), Videos werden nach 7 Tagen gelöscht. Automatisches Zählen kommt später (Code dafür in mp/ und in der Git-Historie).
