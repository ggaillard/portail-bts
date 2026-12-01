-- ═══════════════════════════════════════════════════════════════════════════
--  SÉANCE 8 DU BTS1 — « 72 heures »
--
--  Produit par outils/seances/seance08/generer.py depuis donnees.py (14/11).
--  Titre de récit, dix corrigés (q1…q10), le contrôle d'entrée (cinq notions
--  de la séance 7, chacune doublée de sa certitude), et le créneau : mercredi
--  02/12, 12 h – 12 h 50, ouverture et clôture automatiques. Séance NOTÉE :
--  le quiz compte sur 10 (première réponse), la feuille 2 papier sur 10.
--  Regroupe les anciennes séances 8 (audit) et 9 (remédiation, conformité).
--
--  Bonnes réponses : C A D B C A D B A C — 3 A, 2 B, 3 C, 2 D.
--
--  Les corrigés ne sont réécrits que si personne n'y a répondu ; le contrôle
--  d'entrée n'est jamais réécrit après une première réponse.
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════


-- ─── 1. Le titre de récit ──────────────────────────────────────────────────
update public.seances s
   set titre = 'Séance 8 - 72 heures : auditer, corriger, prouver, déclarer'
  from public.classes c
 where c.id = s.classe_id and c.code = 'BTS1-DEV-2026' and s.numero = 8
   and s.titre is distinct from 'Séance 8 - 72 heures : auditer, corriger, prouver, déclarer';

-- ─── 2. Les dix corrigés ───────────────────────────────────────────────────
with q (numero, cle, bonne, intitule, options, explication) as (values
  (8, 'q1', 'C',
   'Dans la cartographie, deux constats ont un risque de 9 et de 4. Lequel corrige-t-on en premier ?',
   array['celui que l''audit a trouvé en premier', 'celui qui est le plus simple à corriger', 'celui de risque 9, en haut de la matrice', 'les deux en même temps, chacun à moitié'],
   'On corrige du risque le plus haut au plus bas : 9 avant 4. Ni l''ordre de découverte, ni la facilité ne décident.'),

  (8, 'q2', 'A',
   'Pourquoi l''audit range-t-il chaque constat dans une famille du Top 10 ?',
   array['pour savoir quelle parade s''applique', 'pour donner au site une note sur 10', 'parce que la loi impose ce classement à tous', 'pour savoir qui a écrit le code fautif'],
   'La famille dit la parade : une injection se corrige par la requête paramétrée, un contrôle d''accès côté serveur. Et toute l''équipe parle la même langue.'),

  (8, 'q3', 'D',
   'Le serveur rend le rapport 43 à n''importe quel client. Quelle correction traite la cause ?',
   array['cacher le numéro du rapport dans l''adresse', 'remplacer 43 par un numéro long, tiré au hasard', 'retirer le lien vers les rapports du menu', 'vérifier côté serveur à qui est le rapport'],
   'Les trois autres actions rendent la faille moins visible, pas fermée. Seul le serveur peut refuser : 403 si le rapport n''est pas au client connecté.'),

  (8, 'q4', 'B',
   'Comment un site doit-il garder les mots de passe de ses clients ?',
   array['en clair, dans une table bien protégée', 'hachés, avec un algorithme lent comme Argon2', 'chiffrés, avec la clé rangée dans le code', 'dans un fichier texte à part, sur le serveur'],
   'Le hachage est à sens unique : on garde l''empreinte, jamais le mot de passe. Ce qui est chiffré se déchiffre avec la clé.'),

  (8, 'q5', 'C',
   'Le mot de passe de la base était dans le dépôt public. Noah l''efface du fichier. Est-ce suffisant ?',
   array['oui, il n''apparaît plus dans la version actuelle', 'oui, si le dépôt redevient privé dans l''heure', 'non : l''historique le garde, il faut le changer', 'non : il faut supprimer le dépôt et en créer un autre'],
   'Git garde chaque ancien commit : le mot de passe reste lisible, et il a peut-être été copié. Un secret publié est brûlé : on le change, et le nouveau vit hors du dépôt.'),

  (8, 'q6', 'A',
   'Après la correction, à quoi sert le test qui rejoue l''attaque ?',
   array['à prouver que la faille est fermée et le reste', 'à remplacer l''audit de sécurité du site', 'à rendre le pipeline plus rapide', 'à vérifier que les pages s''affichent bien'],
   'Rouge avant la correction, vert après, et relancé à chaque push : si quelqu''un casse la vérification plus tard, le pipeline s''arrête. C''est un test de non-régression.'),

  (8, 'q7', 'D',
   'Sans le journal du serveur, qu''aurait perdu DevSecure ?',
   array['ses données clients, effacées par l''attaque', 'le droit de corriger la faille elle-même', 'le test qui rejoue l''attaque', 'le moyen de savoir ce qui a fui, et quand'],
   'Le journal dit quoi, quand et depuis où. Sans lui, impossible de savoir que l''attaque a eu lieu à 10 h 31, ni quels rapports ont été lus — ni donc ce qu''il faut déclarer.'),

  (8, 'q8', 'B',
   'Une violation de données personnelles présente un risque pour les personnes. Sous quel délai la notifier à la CNIL ?',
   array['24 heures après l''attaque', '72 heures après en avoir eu connaissance', 'un mois, le temps de finir l''enquête', 'aucun délai, si la faille est déjà corrigée'],
   '72 heures, comptées à partir du moment où l''on sait. Si tout n''est pas connu, on notifie ce qu''on sait et on complète ensuite. Les 24 heures sont l''alerte précoce de NIS 2, vers l''ANSSI.'),

  (8, 'q9', 'A',
   'DevSecure perd un portable dont le disque est chiffré : rien n''est lisible. Que doit-elle faire ?',
   array['consigner l''incident dans son registre', 'notifier la CNIL et prévenir tous les clients', 'rien, aucune obligation ne s''applique', 'attendre de voir si les données ressortent'],
   'Sans risque pour les personnes, pas de notification. Mais toute violation se consigne au registre interne : c''est lui que la CNIL demandera.'),

  (8, 'q10', 'C',
   'Les mots de passe des clients ont été copiés en clair. Qui DevSecure doit-elle prévenir ?',
   array['la CNIL seulement, les clients n''ont pas à le savoir', 'ses clients seulement, la CNIL n''est pas concernée', 'la CNIL, puis les personnes concernées, sans tarder', 'personne, si les mots de passe sont changés'],
   'Le risque est élevé : les clients réutilisent souvent le même mot de passe ailleurs. On notifie la CNIL sous 72 h et on prévient les personnes pour qu''elles le changent partout.')
)
insert into public.corriges (seance_id, question, bonne_reponse, intitule, options, explication)
select s.id, q.cle, q.bonne, q.intitule, q.options, q.explication
  from q
  join public.classes c on c.code = 'BTS1-DEV-2026'
  join public.seances s on s.classe_id = c.id and s.numero = q.numero
 where not exists (select 1 from public.corriges co
                    where co.seance_id = s.id and co.question = q.cle);

with q (cle, bonne, intitule, options, explication) as (values
    ('q1', 'C', 'Dans la cartographie, deux constats ont un risque de 9 et de 4. Lequel corrige-t-on en premier ?', array['celui que l''audit a trouvé en premier', 'celui qui est le plus simple à corriger', 'celui de risque 9, en haut de la matrice', 'les deux en même temps, chacun à moitié'], 'On corrige du risque le plus haut au plus bas : 9 avant 4. Ni l''ordre de découverte, ni la facilité ne décident.'),
    ('q2', 'A', 'Pourquoi l''audit range-t-il chaque constat dans une famille du Top 10 ?', array['pour savoir quelle parade s''applique', 'pour donner au site une note sur 10', 'parce que la loi impose ce classement à tous', 'pour savoir qui a écrit le code fautif'], 'La famille dit la parade : une injection se corrige par la requête paramétrée, un contrôle d''accès côté serveur. Et toute l''équipe parle la même langue.'),
    ('q3', 'D', 'Le serveur rend le rapport 43 à n''importe quel client. Quelle correction traite la cause ?', array['cacher le numéro du rapport dans l''adresse', 'remplacer 43 par un numéro long, tiré au hasard', 'retirer le lien vers les rapports du menu', 'vérifier côté serveur à qui est le rapport'], 'Les trois autres actions rendent la faille moins visible, pas fermée. Seul le serveur peut refuser : 403 si le rapport n''est pas au client connecté.'),
    ('q4', 'B', 'Comment un site doit-il garder les mots de passe de ses clients ?', array['en clair, dans une table bien protégée', 'hachés, avec un algorithme lent comme Argon2', 'chiffrés, avec la clé rangée dans le code', 'dans un fichier texte à part, sur le serveur'], 'Le hachage est à sens unique : on garde l''empreinte, jamais le mot de passe. Ce qui est chiffré se déchiffre avec la clé.'),
    ('q5', 'C', 'Le mot de passe de la base était dans le dépôt public. Noah l''efface du fichier. Est-ce suffisant ?', array['oui, il n''apparaît plus dans la version actuelle', 'oui, si le dépôt redevient privé dans l''heure', 'non : l''historique le garde, il faut le changer', 'non : il faut supprimer le dépôt et en créer un autre'], 'Git garde chaque ancien commit : le mot de passe reste lisible, et il a peut-être été copié. Un secret publié est brûlé : on le change, et le nouveau vit hors du dépôt.'),
    ('q6', 'A', 'Après la correction, à quoi sert le test qui rejoue l''attaque ?', array['à prouver que la faille est fermée et le reste', 'à remplacer l''audit de sécurité du site', 'à rendre le pipeline plus rapide', 'à vérifier que les pages s''affichent bien'], 'Rouge avant la correction, vert après, et relancé à chaque push : si quelqu''un casse la vérification plus tard, le pipeline s''arrête. C''est un test de non-régression.'),
    ('q7', 'D', 'Sans le journal du serveur, qu''aurait perdu DevSecure ?', array['ses données clients, effacées par l''attaque', 'le droit de corriger la faille elle-même', 'le test qui rejoue l''attaque', 'le moyen de savoir ce qui a fui, et quand'], 'Le journal dit quoi, quand et depuis où. Sans lui, impossible de savoir que l''attaque a eu lieu à 10 h 31, ni quels rapports ont été lus — ni donc ce qu''il faut déclarer.'),
    ('q8', 'B', 'Une violation de données personnelles présente un risque pour les personnes. Sous quel délai la notifier à la CNIL ?', array['24 heures après l''attaque', '72 heures après en avoir eu connaissance', 'un mois, le temps de finir l''enquête', 'aucun délai, si la faille est déjà corrigée'], '72 heures, comptées à partir du moment où l''on sait. Si tout n''est pas connu, on notifie ce qu''on sait et on complète ensuite. Les 24 heures sont l''alerte précoce de NIS 2, vers l''ANSSI.'),
    ('q9', 'A', 'DevSecure perd un portable dont le disque est chiffré : rien n''est lisible. Que doit-elle faire ?', array['consigner l''incident dans son registre', 'notifier la CNIL et prévenir tous les clients', 'rien, aucune obligation ne s''applique', 'attendre de voir si les données ressortent'], 'Sans risque pour les personnes, pas de notification. Mais toute violation se consigne au registre interne : c''est lui que la CNIL demandera.'),
    ('q10', 'C', 'Les mots de passe des clients ont été copiés en clair. Qui DevSecure doit-elle prévenir ?', array['la CNIL seulement, les clients n''ont pas à le savoir', 'ses clients seulement, la CNIL n''est pas concernée', 'la CNIL, puis les personnes concernées, sans tarder', 'personne, si les mots de passe sont changés'], 'Le risque est élevé : les clients réutilisent souvent le même mot de passe ailleurs. On notifie la CNIL sous 72 h et on prévient les personnes pour qu''elles le changent partout.')
)
update public.corriges co
   set intitule = q.intitule, options = q.options,
       explication = q.explication, bonne_reponse = q.bonne
  from q, public.classes c, public.seances s
 where c.code = 'BTS1-DEV-2026' and s.classe_id = c.id and s.numero = 8
   and co.seance_id = s.id and co.question = q.cle
   and not exists (select 1 from public.reponses r
                    where r.seance_id = s.id and r.question = q.cle);

-- ─── 3. Le contrôle d'entrée — ce qu'il reste de la séance 7 ───────────────
--  Écrit par insert et non par creer_controle(), qui exige est_enseignant().
--  Créé FERMÉ : on l'ouvre depuis le portail le jour J.
do $$
declare v_seance bigint; v_deja int;
begin
  select s.id into v_seance
    from public.seances s join public.classes c on c.id = s.classe_id
   where c.code = 'BTS1-DEV-2026' and s.numero = 8;
  if v_seance is null then
    raise exception 'BTS1-DEV-2026 : pas de séance 8 en base';
  end if;

  select count(*) into v_deja from public.reponses r
   where r.seance_id = v_seance and r.question like 'pre-%';
  if v_deja > 0 then
    raise notice 'Contrôle de la séance 8 : % réponse(s) déjà données, rien n''est réécrit.', v_deja;
    return;
  end if;

  delete from public.corriges where seance_id = v_seance and question like 'pre-%';

  insert into public.corriges (seance_id, question, bonne_reponse, intitule, options, explication)
  select v_seance, q.cle, q.bonne, q.intitule, q.options, q.explication
    from (values

    ('pre-01', 'A',
     'Un risque de vraisemblance 1 et d''impact 3 vaut :',
     array['3, moyen', '1, faible', '4, moyen', '9, élevé'],
     'Risque = vraisemblance × impact : 1 × 3 = 3, la case « moyen ». Peu probable, mais grave.'),

    ('pre-02', 'B',
     'Quelle façon d''écrire la recherche empêche l''injection SQL ?',
     array['coller la saisie au milieu de la requête', 'envoyer la saisie à part : la requête paramétrée', 'interdire l''apostrophe dans tous les champs', 'limiter la recherche à dix résultats'],
     'La requête paramétrée envoie la saisie comme une donnée, jamais comme du code. Interdire l''apostrophe casse O''Brien et se contourne.'),

    ('pre-03', 'D',
     'Qui doit refuser l''accès au rapport d''un autre client ?',
     array['le navigateur de l''utilisateur', 'l''utilisateur lui-même', 'personne, si l''adresse est longue', 'le serveur, à chaque demande'],
     'Le navigateur et l''adresse sont entre les mains de l''utilisateur : seul le serveur peut refuser.'),

    ('pre-04', 'C',
     'Le site utilise une bibliothèque signalée vulnérable. Dans quelle famille du Top 10 ?',
     array['l''injection', 'le contrôle d''accès', 'la chaîne d''approvisionnement logicielle', 'les défaillances d''authentification'],
     'A03 : une faille dans ce qu''on n''a pas écrit reste notre faille. C''était Log4Shell.'),

    ('pre-05', 'A',
     'Que manquait-il au pipeline de DevSecure, mercredi à 10 h 31 ?',
     array['un test qui joue l''attaque', 'un serveur plus puissant', 'une étape de déploiement', 'un deuxième développeur'],
     'Les tests vérifiaient ce que le site doit faire ; aucun ne jouait l''attaque. Sécuriser dès la conception, c''est l''écrire aussi.')

    ) as q(cle, bonne, intitule, options, explication);

  insert into public.corriges (seance_id, question, bonne_reponse, intitule, options, explication)
  select v_seance, 'pre-' || lpad(i::text, 2, '0') || '-c', 'Z',
         'Sur cette notion, vous diriez :',
         array['Je saurais l''expliquer', 'Je crois avoir compris',
               'J''ai un doute', 'Je ne sais plus'],
         null
    from generate_series(1, 5) as i;
end $$;

-- ─── 4. Le créneau : mercredi 02/12, 12 h – 12 h 50, séance notée ──────────
--  L'automate (seances_a_l_heure) ouvre la séance à 12 h et la referme à
--  13 h 05 (fin + 15 min). Seulement si elle n'a jamais été démarrée : une reprogrammation
--  faite depuis le portail n'est pas écrasée au rejeu.
update public.seances s
   set prevue_le   = timestamptz '2026-12-02 12:00:00 Europe/Paris',
       fin_prevue  = timestamptz '2026-12-02 12:50:00 Europe/Paris',
       duree_min   = 50,
       notee       = true,
       auto_ouvrir = true,
       auto_clore  = true
  from public.classes c
 where c.id = s.classe_id and c.code = 'BTS1-DEV-2026' and s.numero = 8
   and s.demarree_le is null
   and (s.prevue_le is null or s.prevue_le < timestamptz '2026-11-26 00:00:00 Europe/Paris');

-- ─── 5. Contrôle ───────────────────────────────────────────────────────────
do $$
declare n int;
begin
  select count(*) into n from public.corriges co
    join public.seances s on s.id = co.seance_id
    join public.classes c on c.id = s.classe_id
   where c.code = 'BTS1-DEV-2026' and s.numero = 8 and co.question ~ '^q[0-9]+$'
     and co.intitule is not null and array_length(co.options, 1) = 4;
  if n <> 10 then raise exception 'séance 8 : % corrigés de quiz complets, 10 attendus', n; end if;

  select max(k) into n from (
    select count(*) as k from public.corriges co
      join public.seances s on s.id = co.seance_id
      join public.classes c on c.id = s.classe_id
     where c.code = 'BTS1-DEV-2026' and s.numero = 8 and co.question ~ '^q[0-9]+$'
     group by co.bonne_reponse) t;
  if n > 3 then raise exception 'une même lettre est bonne % fois sur 10 : motif repérable', n; end if;
end $$;
