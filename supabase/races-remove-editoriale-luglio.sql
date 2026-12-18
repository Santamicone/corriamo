-- Rimozione del lotto di gare inserite il 14/07/2026 (source='editoriale') — SQL #65
-- Sono 43 gare pubblicate (Abruzzo 23, Umbria 18, Toscana 1, Marche 1) caricate in un'unica
-- sessione (07:10–07:17 UTC) dalla pagina admin di ingestione, senza external_ref: la
-- provenienza dei dati non è documentata e, per cautela, si tolgono dal catalogo come quelle
-- di Podisti.Net (#64).
--
-- Filtro (stretto, per non toccare altro): source='editoriale', external_ref nullo, nessun
-- circuito, creata il 14/07/2026 tra le 07:00 e le 07:30 UTC. Restano intatte le 11 gare dei
-- circuiti (Major/SuperHalfs, external_ref valorizzato), AIMS e le segnalazioni utenti.
--
-- Effetti collaterali (già previsti dallo schema):
--   · runs.race_id         → on delete set null (al 18/12/2026 nessun post era collegato)
--   · race_not_duplicates  → on delete cascade
-- Se il lotto non è tra 1 e 60 righe lo script si ferma senza cancellare (atteso: 43;
-- le eventuali righe nascoste dello stesso lotto sono incluse).
-- Rieseguibile (la 2ª volta si ferma perché non trova nulla). Rollback: non c'è.
--
-- Esegui in Supabase Dashboard → SQL Editor. Il risultato finale deve avere rimaste = 0.

create temp table _editoriale_luglio_da_eliminare as
  select id from public.races
  where source = 'editoriale'
    and external_ref is null
    and circuit is null
    and created_at >= timestamptz '2026-07-14 07:00:00+00'
    and created_at <  timestamptz '2026-07-14 07:30:00+00';

do $$
declare n int;
begin
  select count(*) into n from _editoriale_luglio_da_eliminare;
  if n < 1 or n > 60 then
    raise exception 'Lotto inatteso: % righe (atteso ~43). Nessuna cancellazione.', n;
  end if;
end $$;

delete from public.races where id in (select id from _editoriale_luglio_da_eliminare);

select
  (select count(*) from _editoriale_luglio_da_eliminare) as eliminate,
  (select count(*) from public.races r
     where r.id in (select id from _editoriale_luglio_da_eliminare)) as rimaste;
