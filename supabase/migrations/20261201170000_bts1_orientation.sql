-- ═══════════════════════════════════════════════════════════════════════════
--  ORIENTATION SISR / SLAM — le questionnaire de profil du BTS1 (02/12/2026)
--
--  Seize questions, posées une fois, pour aider chacun à choisir son option.
--  Comme « Faisons connaissance » (98) et « Recherche de stage » (97), aucune
--  réponse n'est juste : bonne_reponse vaut « Z », rien ne compte dans un taux
--  de réussite. C'est la séance 96 de la classe : un numéro haut, hors de la
--  progression.
--
--  L'étudiant NE répond PAS dans le portail : il répond dans l'outil
--  « Mon parcours » (ggaillard.github.io/BTS-positionnement-parcours/
--  orientation.html), qui est sur la même origine et reprend donc la session
--  ouverte ici. À la fin, l'outil calcule son profil, le lui montre, et — s'il
--  clique « Envoyer à mon enseignant » — dépose tout d'un coup par
--  deposer_orientation(). Aucune saisie de numéro dans l'outil : sans session,
--  il renvoie vers le portail.
--
--  Lettres : dans les questions à deux choix (or-01 … or-10), A est toujours la
--  réponse « SISR » et B la réponse « SLAM ». L'outil MÉLANGE l'ordre à
--  l'affichage ; la base garde la lettre. Ne pas réordonner les options sans
--  réordonner le calcul de profil de l'outil (orientation.html, POIDS).
--
--  Le profil calculé est déposé lui aussi : or-profil (A … E) et or-pct (la
--  part SLAM, de 0 à 100). La base ne le recalcule pas : la règle vit dans
--  l'outil, à côté des questions, pour qu'on ne puisse changer l'une sans voir
--  l'autre.
--
--  L'enseignant lit le tout dans la carte « Orientation SISR / SLAM » (Bilan) :
--  la répartition des profils, et pour chaque numéro le profil, le choix
--  déclaré, la certitude — et les ÉCARTS, ceux qu'il faut voir en entretien.
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════


-- ─── 1. La séance 96, ouverte, sans créneau ────────────────────────────────
--  Nature « questionnaire » : la bande 90-98 l'exige (contrôle de
--  20260908140000). Mais elle NE DOIT PAS apparaître dans la liste des
--  questionnaires du portail étudiant : on y répondrait question par question
--  par repondre(), sans profil calculé. visible_jusqu_au, posé dans le passé,
--  la retire de mes_questionnaires() sans la fermer — `ouverte` reste le seul
--  verrou de deposer_orientation(). L'interrupteur « Proposé aux étudiants »
--  de la bibliothèque la ferme donc bien : c'est le geste pour arrêter.
insert into public.seances (classe_id, numero, titre, notee, ouverte, nature)
select c.id, 96, 'Orientation SISR ou SLAM', false, true, 'questionnaire'
  from public.classes c
 where c.code = 'BTS1-DEV-2026'
   and not exists (select 1 from public.seances s
                    where s.classe_id = c.id and s.numero = 96);

update public.seances s
   set nature = 'questionnaire', visible_jusqu_au = date '2026-11-30'
  from public.classes c
 where c.id = s.classe_id and c.code = 'BTS1-DEV-2026' and s.numero = 96
   and (s.nature is distinct from 'questionnaire'
        or s.visible_jusqu_au is distinct from date '2026-11-30');

-- La colonne intitule et le tableau options existent depuis 20260901 ; on ne
-- remplit que les clés absentes, pour ne jamais réécrire une question répondue.
insert into public.corriges (seance_id, question, bonne_reponse, explication, intitule, options)
select s.id, q.cle, 'Z',
       'Merci — cette réponse ne compte dans aucune note.',
       q.intitule, q.options
  from public.seances s
  join public.classes c on c.id = s.classe_id
  cross join (values
  -- ── A. Appétences : A = SISR, B = SLAM ──
  ('or-01', 'Vendredi, 17 h. Vous préférez qu''on vous confie…',
   array['relancer le Wi-Fi d''un site client qui ne marche plus',
         'corriger le bug qui bloque la facturation']),
  ('or-02', 'Ce qui vous rend le plus fier, c''est…',
   array['voir une machine ou un réseau repartir grâce à vous',
         'voir des gens se servir d''un outil que vous avez construit']),
  ('or-03', 'Avec vos mains et votre tête, vous préférez…',
   array['brancher, configurer, installer du matériel',
         'écrire, structurer et tester du code']),
  ('or-04', 'Un problème vous plaît quand…',
   array['il faut chercher la panne en éliminant les causes une à une',
         'il faut inventer une solution à partir d''une page blanche']),
  ('or-05', 'Votre journée idéale se passe…',
   array['chez les clients, en déplacement, sur le terrain',
         'en équipe projet, au bureau ou en télétravail']),
  ('or-06', 'Le rythme qui vous va le mieux :',
   array['des interventions courtes, des urgences à régler',
         'des projets de plusieurs semaines, avec des livraisons régulières']),
  ('or-07', 'Les RH doivent créer 50 comptes. Vous proposez…',
   array['un script qui crée les 50 comptes sur le serveur',
         'un formulaire web pour que les RH les créent elles-mêmes']),
  ('or-08', 'Côté cybersécurité, vous vous voyez plutôt…',
   array['configurer le pare-feu et surveiller les attaques',
         'écrire du code qui résiste aux injections et le tester']),
  ('or-09', 'En TP, la question qui vous accroche le plus :',
   array['pourquoi ce service ne répond plus ?',
         'pourquoi ce programme donne un mauvais résultat ?']),
  ('or-10', 'Face à un client, vous cherchez d''abord à comprendre…',
   array['son parc : postes, serveurs, réseau, contraintes',
         'son métier, pour en faire une application']),
  -- ── B. Projection et débouchés ──
  ('or-11', 'Après le BTS, vous vous voyez plutôt…',
   array['travailler tout de suite',
         'continuer : alternance, licence pro ou bachelor',
         'je ne sais pas encore']),
  ('or-12', 'Le stage de 1re année idéal :',
   array['une ESN qui gère les réseaux et les serveurs de ses clients',
         'une équipe qui développe des applications',
         'une entreprise qui fait les deux, pour comparer']),
  ('or-13', 'Le métier qui vous attire le plus aujourd''hui :',
   array['Technicien support',
         'Administrateur systèmes et réseaux',
         'Ingénieur cloud',
         'Analyste cybersécurité (SOC)',
         'Développeur web ou d''applications',
         'Développeur IA, orchestrateur d''agents',
         'Développeur sécurité applicative (DevSecOps)',
         'Ingénieur DevOps',
         'Data engineer ou analyste de données',
         'Consultant ERP (Odoo, Microsoft)',
         'Testeur, automatisation des tests (QA)',
         'Chef de projet ou product owner']),
  ('or-14', 'Pour travailler chez vous, vous disposez de…',
   array['un ordinateur à moi',
         'un ordinateur partagé avec la famille',
         'seulement un téléphone ou une tablette',
         'rien pour l''instant']),
  ('or-15', 'Aujourd''hui, votre choix provisoire :',
   array['SISR', 'SLAM', 'j''hésite']),
  ('or-16', 'Vous êtes sûr de ce choix…',
   array['pas du tout', 'un peu', 'assez', 'tout à fait']),
  -- ── Le profil calculé par l'outil (déposé, jamais recalculé ici) ──
  ('or-profil', 'Profil calculé par le questionnaire',
   array['SISR marqué', 'plutôt SISR', 'mixte', 'plutôt SLAM', 'SLAM marqué'])
  ) as q(cle, intitule, options)
 where c.code = 'BTS1-DEV-2026' and s.numero = 96
   and not exists (select 1 from public.corriges co
                    where co.seance_id = s.id and co.question = q.cle);


-- ─── 2. Côté étudiant — déposer ses réponses, tout d'un coup ───────────────
--  p_reponses : {"or-01":"B", …, "or-profil":"D", "or-pct":"64"}.
--  Clés hors liste ignorées ; lettres contrôlées contre les options de la
--  question ; or-pct doit être un entier de 0 à 100. Un second dépôt
--  REMPLACE le premier en entier (on a le droit de refaire le questionnaire) :
--  les anciennes réponses sont effacées avant d'écrire les nouvelles.
create or replace function public.deposer_orientation(p_reponses jsonb)
returns jsonb language plpgsql volatile security definer set search_path = public as $$
declare
  v_eleve  public.eleves;
  v_seance bigint;
  v_ouvert boolean;
  v_cle    text;
  v_val    text;
  v_nopt   int;
  v_n      int := 0;
begin
  select * into v_eleve from public.eleves where auth_id = auth.uid() limit 1;
  if not found then return jsonb_build_object('ok', false, 'motif', 'non_identifie'); end if;

  select id, ouverte into v_seance, v_ouvert from public.seances
   where classe_id = v_eleve.classe_id and numero = 96;
  if not found then return jsonb_build_object('ok', false, 'motif', 'pas_de_seance'); end if;
  if not v_ouvert then return jsonb_build_object('ok', false, 'motif', 'fermee'); end if;

  if p_reponses is null or jsonb_typeof(p_reponses) <> 'object' then
    return jsonb_build_object('ok', false, 'motif', 'format');
  end if;

  delete from public.reponses
   where eleve_id = v_eleve.id and seance_id = v_seance;

  for v_cle, v_val in select key, value #>> '{}' from jsonb_each(p_reponses) loop
    if v_cle = 'or-pct' then
      if v_val !~ '^[0-9]{1,3}$' or v_val::int > 100 then continue; end if;
    else
      select coalesce(array_length(options, 1), 0) into v_nopt
        from public.corriges where seance_id = v_seance and question = v_cle;
      if not found then continue; end if;
      if v_val is null or length(v_val) <> 1
         or ascii(v_val) < 65 or ascii(v_val) >= 65 + v_nopt then continue; end if;
    end if;

    insert into public.reponses (eleve_id, seance_id, question, reponse, correct, updated_at)
    values (v_eleve.id, v_seance, v_cle, v_val, null, now());
    v_n := v_n + 1;
  end loop;

  return jsonb_build_object('ok', true, 'enregistrees', v_n,
                            'numero', v_eleve.numero, 'le', now());
end; $$;

revoke all on function public.deposer_orientation(jsonb) from public;
grant execute on function public.deposer_orientation(jsonb) to anon, authenticated;


-- ─── 3. Côté étudiant — ce qu'il a déjà déposé (pour le lui redire) ────────
create or replace function public.mon_orientation()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_eleve  public.eleves;
  v_seance bigint;
begin
  select * into v_eleve from public.eleves where auth_id = auth.uid() limit 1;
  if not found then return null; end if;
  select id into v_seance from public.seances
   where classe_id = v_eleve.classe_id and numero = 96;
  if not found then return null; end if;
  return (select jsonb_build_object(
            'numero', v_eleve.numero,
            'le',     max(r.updated_at),
            'reponses', coalesce(jsonb_object_agg(r.question, r.reponse), '{}'::jsonb))
            from public.reponses r
           where r.eleve_id = v_eleve.id and r.seance_id = v_seance);
end; $$;

grant execute on function public.mon_orientation() to anon, authenticated;


-- ─── 4. Côté enseignant — la répartition et chaque numéro ──────────────────
--  Une ligne par élève inscrit, qu'il ait répondu ou non : ceux qui n'ont rien
--  déposé sont ceux qu'on relance.
create or replace function public.orientation_classe(p_classe_id bigint)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_seance bigint;
begin
  if not public.est_enseignant() then
    return jsonb_build_object('ok', false, 'motif', 'refus');
  end if;

  select id into v_seance from public.seances
   where classe_id = p_classe_id and numero = 96;
  if not found then return jsonb_build_object('ok', false, 'motif', 'pas_de_seance'); end if;

  return (
    with par as (
      select e.numero, e.avatar,
             max(r.reponse) filter (where r.question = 'or-profil') as profil,
             max(r.reponse) filter (where r.question = 'or-pct')    as pct,
             max(r.reponse) filter (where r.question = 'or-15')     as choix,
             max(r.reponse) filter (where r.question = 'or-16')     as certitude,
             max(r.reponse) filter (where r.question = 'or-13')     as metier,
             max(r.reponse) filter (where r.question = 'or-14')     as ordi,
             max(r.reponse) filter (where r.question = 'or-11')     as apres,
             max(r.updated_at) as le
        from public.eleves e
        left join public.reponses r on r.eleve_id = e.id and r.seance_id = v_seance
       where e.classe_id = p_classe_id
         and e.numero <> '99'          -- le compte d'essai ne compte jamais
       group by e.numero, e.avatar
    )
    select jsonb_build_object(
      'ok', true,
      'seance_id', v_seance,
      'inscrits',  (select count(*) from par),
      'deposes',   (select count(*) from par where profil is not null),
      'profils',   coalesce((select jsonb_object_agg(profil, n) from (
                      select profil, count(*) as n from par
                       where profil is not null group by profil) t), '{}'::jsonb),
      'choix',     coalesce((select jsonb_object_agg(choix, n) from (
                      select choix, count(*) as n from par
                       where choix is not null group by choix) t), '{}'::jsonb),
      'libelles',  (select jsonb_object_agg(co.question, to_jsonb(co.options))
                      from public.corriges co
                     where co.seance_id = v_seance
                       and co.question in ('or-13', 'or-11', 'or-14', 'or-16', 'or-profil')),
      'eleves',    coalesce((select jsonb_agg(jsonb_build_object(
                      'numero', numero, 'avatar', avatar, 'profil', profil,
                      'pct', pct, 'choix', choix, 'certitude', certitude,
                      'metier', metier, 'ordi', ordi, 'apres', apres, 'le', le)
                    order by numero) from par), '[]'::jsonb))
  );
end; $$;

grant execute on function public.orientation_classe(bigint) to anon, authenticated;
