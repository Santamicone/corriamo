-- Rimozione delle gare importate da Podisti.Net — SQL #64
-- Motivo: la REST API di Podisti.Net è stata chiusa agli accessi anonimi (401) e non
-- esiste alcuna licenza/accordo di riuso dei dati. Import e script sono già stati
-- rimossi dal codice; qui si eliminano le righe già importate (source = 'podisti'),
-- comprese quelle nascoste (status 'rejected') e le eventuali 'pending'.
--
-- Effetti collaterali (già previsti dallo schema):
--   · runs.race_id         → on delete set null (i post community restano, senza gara collegata;
--                            al 18/12/2026 nessun post era collegato a una gara Podisti)
--   · race_not_duplicates  → on delete cascade (coppie "non è un doppione" che le riguardano)
-- Non tocca le altre fonti (aims, editoriale, utente, fidal). Rieseguibile (la 2ª volta elimina 0).
--
-- Esegui in Supabase Dashboard → SQL Editor. Il risultato finale deve avere rimaste = 0.
-- Rollback: non c'è (i dati vengono cancellati); si ripopolerebbero solo con un nuovo import.

create temp table _podisti_da_eliminare as
  select id from public.races where source = 'podisti';

-- Quanti post community risulteranno scollegati (informativo)
-- select count(*) from public.runs where race_id in (select id from _podisti_da_eliminare);

delete from public.races where id in (select id from _podisti_da_eliminare);

select
  (select count(*) from _podisti_da_eliminare)            as eliminate,
  (select count(*) from public.races where source = 'podisti') as rimaste;
