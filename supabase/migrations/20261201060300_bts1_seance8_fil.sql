-- ═══════════════════════════════════════════════════════════════════════════
--  SÉANCE 8 DU BTS1 — les questions au fil de l'heure
--
--  Produit par outils/seances/seance08/generer.py. Sept questions placées dans
--  les actes (blocs `!!! fil` de la trace), juste après la notion qu'elles
--  vérifient. Chacune suivie d'une certitude fNN-c, sans corrigé.
--  fil_seance() existe déjà (20261103210000) : rien à redéfinir.
--  Les corrigés ne sont réécrits que si personne n'y a répondu.
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════

with q (cle, bonne, intitule, options, explication) as (values
    ('f01', 'B', 'Dans une cartographie des risques, que note-t-on pour chaque constat ?', array['le nom de la personne qui a écrit le code', 'sa famille et son risque, vraisemblance × impact', 'le prix de la correction', 'la date de mise en ligne du site'], 'La famille dit la parade, le risque dit l''ordre. On cherche des failles, pas des coupables.'),
    ('f02', 'D', 'Deux constats ont le même risque. Lequel corrige-t-on d''abord ?', array['le plus récent', 'le plus facile à expliquer', 'celui trouvé par un outil', 'celui qui fait le plus de dégâts'], 'À risque égal, on départage par l''impact, puis par ce qui est déjà exploité.'),
    ('f03', 'A', 'Un pirate copie la table des mots de passe hachés. Qu''obtient-il ?', array['des empreintes, pas les mots de passe', 'tous les mots de passe, lisibles tels quels', 'la clé qui déchiffre les mots de passe', 'une table vide'], 'Le hachage est à sens unique. Il pourra essayer de deviner, mais un algorithme lent avec un sel rend l''essai très long.'),
    ('f04', 'C', 'Le mot de passe de la base est effacé du fichier, mais il était dans le dépôt depuis un mois. Que faut-il encore faire ?', array['rien, il n''est plus dans le fichier', 'renommer le fichier qui le contenait', 'le changer : l''historique le garde', 'renommer le dépôt'], 'Chaque ancien commit contient encore le mot de passe. Un secret publié est brûlé : on le change.'),
    ('f05', 'B', 'La faille est corrigée, le test de l''attaque est vert. Faut-il le garder ?', array['non, il a rempli son rôle', 'oui : il empêchera la faille de revenir', 'non, il ralentit le pipeline', 'seulement jusqu''au prochain audit'], 'C''est un test de non-régression : relancé à chaque push, il arrête le pipeline si la faille revient.'),
    ('f06', 'D', 'Le délai de 72 heures part de quel moment ?', array['de la fin de l''enquête', 'de la correction de la faille', 'du jour où la presse en parle', 'du moment où l''on a connaissance de la violation'], 'Le compteur part du moment où l''on sait — pour DevSecure, mercredi vers 11 h.'),
    ('f07', 'A', 'Laquelle de ces informations est une donnée personnelle ?', array['l''adresse e-mail d''un contact client', 'le code source du site', 'le nombre de projets en cours', 'le nom d''une entreprise cliente'], 'Une donnée personnelle désigne une personne. Un e-mail nominatif, oui ; le nom d''une entreprise, non.')
)
insert into public.corriges (seance_id, question, bonne_reponse, intitule, options, explication)
select s.id, q.cle, q.bonne, q.intitule, q.options, q.explication
  from q
  join public.classes c on c.code = 'BTS1-DEV-2026'
  join public.seances s on s.classe_id = c.id and s.numero = 8
 where not exists (select 1 from public.corriges co
                    where co.seance_id = s.id and co.question = q.cle);

with q (cle, bonne, intitule, options, explication) as (values
    ('f01', 'B', 'Dans une cartographie des risques, que note-t-on pour chaque constat ?', array['le nom de la personne qui a écrit le code', 'sa famille et son risque, vraisemblance × impact', 'le prix de la correction', 'la date de mise en ligne du site'], 'La famille dit la parade, le risque dit l''ordre. On cherche des failles, pas des coupables.'),
    ('f02', 'D', 'Deux constats ont le même risque. Lequel corrige-t-on d''abord ?', array['le plus récent', 'le plus facile à expliquer', 'celui trouvé par un outil', 'celui qui fait le plus de dégâts'], 'À risque égal, on départage par l''impact, puis par ce qui est déjà exploité.'),
    ('f03', 'A', 'Un pirate copie la table des mots de passe hachés. Qu''obtient-il ?', array['des empreintes, pas les mots de passe', 'tous les mots de passe, lisibles tels quels', 'la clé qui déchiffre les mots de passe', 'une table vide'], 'Le hachage est à sens unique. Il pourra essayer de deviner, mais un algorithme lent avec un sel rend l''essai très long.'),
    ('f04', 'C', 'Le mot de passe de la base est effacé du fichier, mais il était dans le dépôt depuis un mois. Que faut-il encore faire ?', array['rien, il n''est plus dans le fichier', 'renommer le fichier qui le contenait', 'le changer : l''historique le garde', 'renommer le dépôt'], 'Chaque ancien commit contient encore le mot de passe. Un secret publié est brûlé : on le change.'),
    ('f05', 'B', 'La faille est corrigée, le test de l''attaque est vert. Faut-il le garder ?', array['non, il a rempli son rôle', 'oui : il empêchera la faille de revenir', 'non, il ralentit le pipeline', 'seulement jusqu''au prochain audit'], 'C''est un test de non-régression : relancé à chaque push, il arrête le pipeline si la faille revient.'),
    ('f06', 'D', 'Le délai de 72 heures part de quel moment ?', array['de la fin de l''enquête', 'de la correction de la faille', 'du jour où la presse en parle', 'du moment où l''on a connaissance de la violation'], 'Le compteur part du moment où l''on sait — pour DevSecure, mercredi vers 11 h.'),
    ('f07', 'A', 'Laquelle de ces informations est une donnée personnelle ?', array['l''adresse e-mail d''un contact client', 'le code source du site', 'le nombre de projets en cours', 'le nom d''une entreprise cliente'], 'Une donnée personnelle désigne une personne. Un e-mail nominatif, oui ; le nom d''une entreprise, non.')
)
update public.corriges co
   set intitule = q.intitule, options = q.options,
       explication = q.explication, bonne_reponse = q.bonne
  from q, public.classes c, public.seances s
 where c.code = 'BTS1-DEV-2026' and s.classe_id = c.id and s.numero = 8
   and co.seance_id = s.id and co.question = q.cle
   and not exists (select 1 from public.reponses r
                    where r.seance_id = s.id and r.question = q.cle);

do $$
declare n int;
begin
  select count(*) into n from public.corriges co
    join public.seances s on s.id = co.seance_id
    join public.classes c on c.id = s.classe_id
   where c.code = 'BTS1-DEV-2026' and s.numero = 8 and co.question ~ '^f[0-9]+$';
  if n <> 7 then raise exception 'séance 8 : % question(s) au fil, 7 attendues', n; end if;
end $$;
