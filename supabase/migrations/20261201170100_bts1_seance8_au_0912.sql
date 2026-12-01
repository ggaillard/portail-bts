-- ═══════════════════════════════════════════════════════════════════════════
--  SÉANCE 8 DU BTS1 — décalée au mercredi 09/12 (décision du 01/12/2026)
--
--  Le mercredi 02/12 est pris par la séance d'orientation SISR / SLAM
--  (séance 96, sans créneau : on l'ouvre à la main). La séance 8 « 72 heures »
--  passe au mercredi 09/12, même horaire, ouverture et clôture automatiques
--  inchangées. La séance 9 n'est plus jouée au semestre 1.
--
--  Ne touche qu'une séance 8 encore programmée le 02/12 : si elle a déjà été
--  déplacée à la main, on la laisse. 20261201060000 ne la ramène pas au 02/12
--  (sa condition ne réécrit qu'une date absente ou antérieure au 26/11).
--
--  Rejouable sans risque.
-- ═══════════════════════════════════════════════════════════════════════════

update public.seances s
   set prevue_le  = timestamptz '2026-12-09 12:00:00 Europe/Paris',
       fin_prevue = timestamptz '2026-12-09 12:50:00 Europe/Paris'
  from public.classes c
 where c.id = s.classe_id and c.code = 'BTS1-DEV-2026' and s.numero = 8
   and s.demarree_le is null
   and s.prevue_le = timestamptz '2026-12-02 12:00:00 Europe/Paris';
