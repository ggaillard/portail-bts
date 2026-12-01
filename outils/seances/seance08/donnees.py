# ─── Séance 8 du BTS1 — « 72 heures » : la SEULE source ────────────────────
#
# Écrit le 01/12/2026. Regroupe les anciennes séances 8 (audit) et 9
# (remédiation, conformité) : il ne reste que deux créneaux au semestre 1.
# Séance NOTÉE : quiz sur 10 (première réponse) + feuille 2 papier sur 10.
# Son contrôle d'entrée porte sur les cinq concepts de la séance 7.
# generer.py écrit les migrations ET insère les blocs dans la trace.

N = 8

# Le quiz, noté. Bonnes réponses : C A D B C A D B A C (3 A, 2 B, 3 C, 2 D).
Q = [
 (1,'C',"Dans la cartographie, deux constats ont un risque de 9 et de 4. Lequel corrige-t-on en premier ?",
  ["celui que l'audit a trouvé en premier","celui qui est le plus simple à corriger","celui de risque 9, en haut de la matrice","les deux en même temps, chacun à moitié"],
  "On corrige du risque le plus haut au plus bas : 9 avant 4. Ni l'ordre de découverte, ni la facilité ne décident."),
 (2,'A',"Pourquoi l'audit range-t-il chaque constat dans une famille du Top 10 ?",
  ["pour savoir quelle parade s'applique","pour donner au site une note sur 10","parce que la loi impose ce classement à tous","pour savoir qui a écrit le code fautif"],
  "La famille dit la parade : une injection se corrige par la requête paramétrée, un contrôle d'accès côté serveur. Et toute l'équipe parle la même langue."),
 (3,'D',"Le serveur rend le rapport 43 à n'importe quel client. Quelle correction traite la cause ?",
  ["cacher le numéro du rapport dans l'adresse","remplacer 43 par un numéro long, tiré au hasard","retirer le lien vers les rapports du menu","vérifier côté serveur à qui est le rapport"],
  "Les trois autres actions rendent la faille moins visible, pas fermée. Seul le serveur peut refuser : 403 si le rapport n'est pas au client connecté."),
 (4,'B',"Comment un site doit-il garder les mots de passe de ses clients ?",
  ["en clair, dans une table bien protégée","hachés, avec un algorithme lent comme Argon2","chiffrés, avec la clé rangée dans le code","dans un fichier texte à part, sur le serveur"],
  "Le hachage est à sens unique : on garde l'empreinte, jamais le mot de passe. Ce qui est chiffré se déchiffre avec la clé."),
 (5,'C',"Le mot de passe de la base était dans le dépôt public. Noah l'efface du fichier. Est-ce suffisant ?",
  ["oui, il n'apparaît plus dans la version actuelle","oui, si le dépôt redevient privé dans l'heure","non : l'historique le garde, il faut le changer","non : il faut supprimer le dépôt et en créer un autre"],
  "Git garde chaque ancien commit : le mot de passe reste lisible, et il a peut-être été copié. Un secret publié est brûlé : on le change, et le nouveau vit hors du dépôt."),
 (6,'A',"Après la correction, à quoi sert le test qui rejoue l'attaque ?",
  ["à prouver que la faille est fermée et le reste","à remplacer l'audit de sécurité du site","à rendre le pipeline plus rapide","à vérifier que les pages s'affichent bien"],
  "Rouge avant la correction, vert après, et relancé à chaque push : si quelqu'un casse la vérification plus tard, le pipeline s'arrête. C'est un test de non-régression."),
 (7,'D',"Sans le journal du serveur, qu'aurait perdu DevSecure ?",
  ["ses données clients, effacées par l'attaque","le droit de corriger la faille elle-même","le test qui rejoue l'attaque","le moyen de savoir ce qui a fui, et quand"],
  "Le journal dit quoi, quand et depuis où. Sans lui, impossible de savoir que l'attaque a eu lieu à 10 h 31, ni quels rapports ont été lus — ni donc ce qu'il faut déclarer."),
 (8,'B',"Une violation de données personnelles présente un risque pour les personnes. Sous quel délai la notifier à la CNIL ?",
  ["24 heures après l'attaque","72 heures après en avoir eu connaissance","un mois, le temps de finir l'enquête","aucun délai, si la faille est déjà corrigée"],
  "72 heures, comptées à partir du moment où l'on sait. Si tout n'est pas connu, on notifie ce qu'on sait et on complète ensuite. Les 24 heures sont l'alerte précoce de NIS 2, vers l'ANSSI."),
 (9,'A',"DevSecure perd un portable dont le disque est chiffré : rien n'est lisible. Que doit-elle faire ?",
  ["consigner l'incident dans son registre","notifier la CNIL et prévenir tous les clients","rien, aucune obligation ne s'applique","attendre de voir si les données ressortent"],
  "Sans risque pour les personnes, pas de notification. Mais toute violation se consigne au registre interne : c'est lui que la CNIL demandera."),
 (10,'C',"Les mots de passe des clients ont été copiés en clair. Qui DevSecure doit-elle prévenir ?",
  ["la CNIL seulement, les clients n'ont pas à le savoir","ses clients seulement, la CNIL n'est pas concernée","la CNIL, puis les personnes concernées, sans tarder","personne, si les mots de passe sont changés"],
  "Le risque est élevé : les clients réutilisent souvent le même mot de passe ailleurs. On notifie la CNIL sous 72 h et on prévient les personnes pour qu'elles le changent partout."),
]

# Le contrôle d'entrée : les cinq concepts de la séance 7, DANS LEUR ORDRE.
PRE = [
 ('pre-01','A',"Un risque de vraisemblance 1 et d'impact 3 vaut :",
  ["3, moyen","1, faible","4, moyen","9, élevé"],
  "Risque = vraisemblance × impact : 1 × 3 = 3, la case « moyen ». Peu probable, mais grave."),
 ('pre-02','B',"Quelle façon d'écrire la recherche empêche l'injection SQL ?",
  ["coller la saisie au milieu de la requête","envoyer la saisie à part : la requête paramétrée","interdire l'apostrophe dans tous les champs","limiter la recherche à dix résultats"],
  "La requête paramétrée envoie la saisie comme une donnée, jamais comme du code. Interdire l'apostrophe casse O'Brien et se contourne."),
 ('pre-03','D',"Qui doit refuser l'accès au rapport d'un autre client ?",
  ["le navigateur de l'utilisateur","l'utilisateur lui-même","personne, si l'adresse est longue","le serveur, à chaque demande"],
  "Le navigateur et l'adresse sont entre les mains de l'utilisateur : seul le serveur peut refuser."),
 ('pre-04','C',"Le site utilise une bibliothèque signalée vulnérable. Dans quelle famille du Top 10 ?",
  ["l'injection","le contrôle d'accès","la chaîne d'approvisionnement logicielle","les défaillances d'authentification"],
  "A03 : une faille dans ce qu'on n'a pas écrit reste notre faille. C'était Log4Shell."),
 ('pre-05','A',"Que manquait-il au pipeline de DevSecure, mercredi à 10 h 31 ?",
  ["un test qui joue l'attaque","un serveur plus puissant","une étape de déploiement","un deuxième développeur"],
  "Les tests vérifiaient ce que le site doit faire ; aucun ne jouait l'attaque. Sécuriser dès la conception, c'est l'écrire aussi."),
]

CONCEPTS = [
 "La cartographie des risques — un audit range chaque constat dans une famille et le mesure : vraisemblance × impact fixe l'ordre de correction. [1 2]",
 "Corriger la cause — requête paramétrée, contrôle côté serveur, mise à jour : on supprime le défaut, on ne cache pas le symptôme. [3]",
 "Mots de passe et secrets — un mot de passe se hache avec un algorithme lent ; un secret publié se change, l'effacer ne suffit pas. [4 5]",
 "Prouver la correction — le test qui rejoue l'attaque passe du rouge au vert et reste dans le pipeline ; le journal prouve ce qui s'est passé. [6 7]",
 "Les 72 heures — une violation de données personnelles se consigne, se notifie à la CNIL sous 72 h et s'annonce aux personnes si le risque est élevé. [8 9 10]",
]

ACCUEIL_MIN = 3
PASSAGES = {
 1: ('C', "Le constat « mot de passe de la base écrit dans le dépôt public » : vraisemblance 3, impact 3. Son risque vaut :",
     ["3", "6", "9", "2"],
     "3 × 3 = 9 : la case la plus haute. Il fait partie des premiers à corriger."),
 2: ('A', "Quelle est la correction à la racine d'une bibliothèque signalée vulnérable ?",
     ["la mettre à jour vers une version corrigée", "la renommer dans le projet",
      "cacher son numéro de version", "attendre la prochaine attaque"],
     "La mise à jour supprime la cause. Un outil dans le pipeline peut ensuite signaler les prochaines versions vulnérables."),
 3: ('D', "Une fois la faille corrigée, le test « le rapport d'un autre client est refusé » est :",
     ["rouge", "supprimé, il ne sert plus", "lancé une seule fois, à la main", "vert, et relancé à chaque push"],
     "Vert après la correction, et gardé dans le dépôt : il empêche la faille de revenir."),
 4: ('A', "Sami a lu le journal mercredi vers 11 h. Jusqu'à quand DevSecure peut-elle notifier la CNIL ?",
     ["samedi, 11 h", "vendredi, 11 h", "lundi, 11 h", "jeudi, 11 h"],
     "72 heures à partir du moment où l'on sait : mercredi 11 h + 3 jours = samedi 11 h."),
 5: None,   # « Ouvrez le capot » : deux minutes sur cnil.fr.
}

# Les questions au fil de l'heure — non notées, au plus 2 par lettre.
# (clé, bonne, énoncé, options, explication, marqueur de la trace)
FIL = [
 ('f01', 'B', "Dans une cartographie des risques, que note-t-on pour chaque constat ?",
  ["le nom de la personne qui a écrit le code", "sa famille et son risque, vraisemblance × impact",
   "le prix de la correction", "la date de mise en ligne du site"],
  "La famille dit la parade, le risque dit l'ordre. On cherche des failles, pas des coupables.", "<<FIL1>>"),
 ('f02', 'D', "Deux constats ont le même risque. Lequel corrige-t-on d'abord ?",
  ["le plus récent", "le plus facile à expliquer", "celui trouvé par un outil", "celui qui fait le plus de dégâts"],
  "À risque égal, on départage par l'impact, puis par ce qui est déjà exploité.", "<<FIL2>>"),
 ('f03', 'A', "Un pirate copie la table des mots de passe hachés. Qu'obtient-il ?",
  ["des empreintes, pas les mots de passe", "tous les mots de passe, lisibles tels quels",
   "la clé qui déchiffre les mots de passe", "une table vide"],
  "Le hachage est à sens unique. Il pourra essayer de deviner, mais un algorithme lent avec un sel rend l'essai très long.", "<<FIL3>>"),
 ('f04', 'C', "Le mot de passe de la base est effacé du fichier, mais il était dans le dépôt depuis un mois. Que faut-il encore faire ?",
  ["rien, il n'est plus dans le fichier", "renommer le fichier qui le contenait",
   "le changer : l'historique le garde", "renommer le dépôt"],
  "Chaque ancien commit contient encore le mot de passe. Un secret publié est brûlé : on le change.", "<<FIL4>>"),
 ('f05', 'B', "La faille est corrigée, le test de l'attaque est vert. Faut-il le garder ?",
  ["non, il a rempli son rôle", "oui : il empêchera la faille de revenir",
   "non, il ralentit le pipeline", "seulement jusqu'au prochain audit"],
  "C'est un test de non-régression : relancé à chaque push, il arrête le pipeline si la faille revient.", "<<FIL5>>"),
 ('f06', 'D', "Le délai de 72 heures part de quel moment ?",
  ["de la fin de l'enquête", "de la correction de la faille",
   "du jour où la presse en parle", "du moment où l'on a connaissance de la violation"],
  "Le compteur part du moment où l'on sait — pour DevSecure, mercredi vers 11 h.", "<<FIL6>>"),
 ('f07', 'A', "Laquelle de ces informations est une donnée personnelle ?",
  ["l'adresse e-mail d'un contact client", "le code source du site",
   "le nombre de projets en cours", "le nom d'une entreprise cliente"],
  "Une donnée personnelle désigne une personne. Un e-mail nominatif, oui ; le nom d'une entreprise, non.", "<<FIL7>>"),
]

# Le commentaire de la grille de révision, par tranche de score.
GRILLE = """    - **8 à 10** — Vous savez mener l'heure d'après une attaque : trier, corriger,
      prouver, déclarer. C'est le cœur du métier DevSecOps.
    - **5 à 7** — Reprenez les deux tableaux qui comptent : la cartographie de
      l'acte I, et les trois obligations du RGPD de l'acte IV.
    - **0 à 4** — Retenez **trois** choses : on corrige du risque le plus haut au
      plus bas ; un mot de passe se hache, un secret publié se change ; une fuite
      de données personnelles se notifie à la CNIL sous 72 heures.
"""
