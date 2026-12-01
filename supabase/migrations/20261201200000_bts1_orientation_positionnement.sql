-- ═══════════════════════════════════════════════════════════════════════════
--  ORIENTATION SISR / SLAM — le positionnement du semestre 1 (01/12/2026, soir)
--
--  La page d'orientation (BTS-positionnement-parcours/orientation.html) commence
--  désormais par le positionnement du BTS1, semestre 1 : quatre compétences
--  (web, données, DevOps, sécurité), questions adaptatives tirées de profils.js
--  (profil « bts1-s1 »). Le niveau atteint (0 à 4) est déposé avec le reste par
--  deposer_orientation(), sous pos-web, pos-data, pos-devops, pos-secu, en
--  lettres : A = niveau 0 … E = niveau 4.
--
--  deposer_orientation() n'accepte que les clés qui ont un corrigé : on pose
--  donc les quatre corrigés (bonne_reponse « Z », comme le reste de la séance 96)
--  et on réécrit orientation_classe() pour qu'elle rende ces niveaux — par élève
--  et en répartition, sans numéro, pour la projection.
--
--  ⚠️ orientation_classe() est RÉÉCRITE EN ENTIER ici : c'est cette définition
--  qui gagne sur celle de 20261201170000.
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════

insert into public.corriges (seance_id, question, bonne_reponse, explication, intitule, options)
select s.id, q.cle, 'Z', 'Positionnement : un niveau, pas une note.', q.intitule,
       array['niveau 0', 'niveau 1', 'niveau 2', 'niveau 3', 'niveau 4']
  from public.seances s
  join public.classes c on c.id = s.classe_id
  cross join (values
    ('pos-web',    'Positionnement · Web et applications'),
    ('pos-data',   'Positionnement · Données'),
    ('pos-devops', 'Positionnement · DevOps : Git, CI/CD, conteneurs'),
    ('pos-secu',   'Positionnement · Sécurité et conformité')
  ) as q(cle, intitule)
 where c.code = 'BTS1-DEV-2026' and s.numero = 96
   and not exists (select 1 from public.corriges co
                    where co.seance_id = s.id and co.question = q.cle);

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
             max(r.reponse) filter (where r.question = 'pos-web')    as pos_web,
             max(r.reponse) filter (where r.question = 'pos-data')   as pos_data,
             max(r.reponse) filter (where r.question = 'pos-devops') as pos_devops,
             max(r.reponse) filter (where r.question = 'pos-secu')   as pos_secu,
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
      'positionnement', jsonb_build_object(
          'web',    coalesce((select jsonb_object_agg(pos_web, n)    from (select pos_web,    count(*) n from par where pos_web    is not null group by pos_web) t),    '{}'::jsonb),
          'data',   coalesce((select jsonb_object_agg(pos_data, n)   from (select pos_data,   count(*) n from par where pos_data   is not null group by pos_data) t),   '{}'::jsonb),
          'devops', coalesce((select jsonb_object_agg(pos_devops, n) from (select pos_devops, count(*) n from par where pos_devops is not null group by pos_devops) t), '{}'::jsonb),
          'secu',   coalesce((select jsonb_object_agg(pos_secu, n)   from (select pos_secu,   count(*) n from par where pos_secu   is not null group by pos_secu) t),   '{}'::jsonb)),
      'libelles',  (select jsonb_object_agg(co.question, to_jsonb(co.options))
                      from public.corriges co
                     where co.seance_id = v_seance
                       and co.question in ('or-13', 'or-11', 'or-14', 'or-16', 'or-profil')),
      'eleves',    coalesce((select jsonb_agg(jsonb_build_object(
                      'numero', numero, 'avatar', avatar, 'profil', profil,
                      'pct', pct, 'choix', choix, 'certitude', certitude,
                      'metier', metier, 'ordi', ordi, 'apres', apres, 'le', le,
                      'pos', jsonb_build_object('web', pos_web, 'data', pos_data,
                                                'devops', pos_devops, 'secu', pos_secu))
                    order by numero) from par), '[]'::jsonb))
  );
end; $$;

grant execute on function public.orientation_classe(bigint) to anon, authenticated;
