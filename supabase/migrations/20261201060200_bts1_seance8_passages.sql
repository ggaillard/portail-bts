-- ═══════════════════════════════════════════════════════════════════════════
--  SÉANCE 8 DU BTS1 — les points de passage, un par acte
--
--  Produit par outils/seances/seance08/generer.py. Un point par acte daté.
--  Fin d'acte = 3 min d'accueil + les durées de la trace (dernier acte à la
--  34e minute). Après un premier passage, seule l'explication change, jamais
--  la bonne lettre — la règle du 16/09.
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════

with p (acte, titre, fin_min, intitule, options, bonne, explication) as (values
    (1, 'L''audit éclair', 10, 'Le constat « mot de passe de la base écrit dans le dépôt public » : vraisemblance 3, impact 3. Son risque vaut :', array['3', '6', '9', '2'], 'C', '3 × 3 = 9 : la case la plus haute. Il fait partie des premiers à corriger.'),
    (2, 'Corriger à la racine', 18, 'Quelle est la correction à la racine d''une bibliothèque signalée vulnérable ?', array['la mettre à jour vers une version corrigée', 'la renommer dans le projet', 'cacher son numéro de version', 'attendre la prochaine attaque'], 'A', 'La mise à jour supprime la cause. Un outil dans le pipeline peut ensuite signaler les prochaines versions vulnérables.'),
    (3, 'Prouver que c''est corrigé', 24, 'Une fois la faille corrigée, le test « le rapport d''un autre client est refusé » est :', array['rouge', 'supprimé, il ne sert plus', 'lancé une seule fois, à la main', 'vert, et relancé à chaque push'], 'D', 'Vert après la correction, et gardé dans le dépôt : il empêche la faille de revenir.'),
    (4, 'Les 72 heures', 32, 'Sami a lu le journal mercredi vers 11 h. Jusqu''à quand DevSecure peut-elle notifier la CNIL ?', array['samedi, 11 h', 'vendredi, 11 h', 'lundi, 11 h', 'jeudi, 11 h'], 'A', '72 heures à partir du moment où l''on sait : mercredi 11 h + 3 jours = samedi 11 h.'),
    (5, 'Ouvrez le capot', 34, null::text, null::text[], null::text, null::text)
)
insert into public.points_passage (seance_id, acte, titre, fin_min, intitule, options, bonne, explication)
select s.id, p.acte, p.titre, p.fin_min, p.intitule, p.options, p.bonne, p.explication
  from p
  join public.classes c on c.code = 'BTS1-DEV-2026'
  join public.seances s on s.classe_id = c.id and s.numero = 8
on conflict (seance_id, acte) do update
   set titre       = excluded.titre,
       fin_min     = excluded.fin_min,
       intitule    = excluded.intitule,
       options     = excluded.options,
       explication = excluded.explication,
       bonne       = case when exists (select 1 from public.passages pa
                                        where pa.seance_id = points_passage.seance_id
                                          and pa.acte = points_passage.acte)
                          then points_passage.bonne else excluded.bonne end;

do $$
declare n int;
begin
  select count(*) into n from public.points_passage pp
    join public.seances s on s.id = pp.seance_id
    join public.classes c on c.id = s.classe_id
   where c.code = 'BTS1-DEV-2026' and s.numero = 8;
  if n < 5 then raise exception 'séance 8 : % point(s) de passage, 5 attendus', n; end if;
end $$;
