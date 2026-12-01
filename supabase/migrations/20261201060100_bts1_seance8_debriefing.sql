-- ═══════════════════════════════════════════════════════════════════════════
--  SÉANCE 8 DU BTS1 — les cinq concepts, projetés en fin d'heure
--
--  Produit par outils/seances/seance08/generer.py. Écrits par
--  migration_definir_concepts() (20260924061000), réponse LUE : un refus fait
--  échouer la migration au lieu de passer au vert sans rien écrire.
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════

do $$
declare v_id bigint; v_r jsonb;
begin
  select s.id into v_id from public.seances s
    join public.classes c on c.id = s.classe_id
   where c.code = 'BTS1-DEV-2026' and s.numero = 8;
  if v_id is null then
    raise exception 'BTS1-DEV-2026 : pas de séance 8 en base';
  end if;
  v_r := public.migration_definir_concepts(v_id, concat_ws(E'\n',
      'La cartographie des risques — un audit range chaque constat dans une famille et le mesure : vraisemblance × impact fixe l''ordre de correction. [1 2]',
      'Corriger la cause — requête paramétrée, contrôle côté serveur, mise à jour : on supprime le défaut, on ne cache pas le symptôme. [3]',
      'Mots de passe et secrets — un mot de passe se hache avec un algorithme lent ; un secret publié se change, l''effacer ne suffit pas. [4 5]',
      'Prouver la correction — le test qui rejoue l''attaque passe du rouge au vert et reste dans le pipeline ; le journal prouve ce qui s''est passé. [6 7]',
      'Les 72 heures — une violation de données personnelles se consigne, se notifie à la CNIL sous 72 h et s''annonce aux personnes si le risque est élevé. [8 9 10]'));
  if not coalesce((v_r->>'ok')::boolean, false) then
    raise exception 'concepts de la séance 8 non écrits : %', v_r;
  end if;
end $$;
