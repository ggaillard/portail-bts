-- ═══════════════════════════════════════════════════════════════════════════
--  SÉANCE 7 DU BTS1 — 50 minutes, pas plus (demande du 24/11/2026)
--
--  Créneau ramené à 12 h – 12 h 50 (durée 50 min : la cadence du portail se
--  calcule sur cette durée). Points de passage recalés sur les nouvelles
--  durées de la trace : 3 min d'accueil + actes de 7, 8, 8, 6 et 2 min,
--  fin des actes à la 34e minute ; restent le quiz (≈ 5 min) puis la
--  feuille 2 sur papier (10 min).
--
--  Ne touche une séance que si elle n'a jamais été démarrée. Rejouable.
-- ═══════════════════════════════════════════════════════════════════════════

update public.seances s
   set duree_min  = 50,
       fin_prevue = timestamptz '2026-11-25 12:50:00 Europe/Paris'
  from public.classes c
 where c.id = s.classe_id and c.code = 'BTS1-DEV-2026' and s.numero = 7
   and s.demarree_le is null
   and s.prevue_le = timestamptz '2026-11-25 12:00:00 Europe/Paris';

update public.points_passage pp
   set fin_min = v.fin_min
  from (values (1, 10), (2, 18), (3, 26), (4, 32), (5, 34)) as v (acte, fin_min),
       public.seances s
  join public.classes c on c.id = s.classe_id
 where c.code = 'BTS1-DEV-2026' and s.numero = 7
   and pp.seance_id = s.id and pp.acte = v.acte;

-- ─── Contrôle ──────────────────────────────────────────────────────────────
do $$
declare n int; m int;
begin
  select max(pp.fin_min), count(*) into m, n
    from public.points_passage pp
    join public.seances s on s.id = pp.seance_id
    join public.classes c on c.id = s.classe_id
   where c.code = 'BTS1-DEV-2026' and s.numero = 7;
  if n > 0 and m > 40 then
    raise exception 'séance 7 : dernier point de passage à la %e minute, 34 attendue', m;
  end if;
end $$;
