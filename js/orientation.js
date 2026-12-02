// ── Orientation SISR / SLAM et positionnement S1 — la carte de Bilan (02/12/2026) ──
//
// Le questionnaire se passe hors du portail, dans l'outil « Mon parcours »
// (BTS-positionnement-parcours/orientation.html), qui dépose les réponses par
// deposer_orientation() sur la séance 96 de la classe. Ici, on les lit avec
// orientation_classe().
//
// Deux lectures, dans cet ordre :
//   1. la RÉPARTITION des profils et des choix, sans un seul numéro : c'est ce
//      qui se projette à la classe en fin d'heure ;
//   2. « À voir en entretien », puis élève par élève (replié) : les ÉCARTS —
//      choix déclaré contraire au profil, certitude faible, hésitation, SLAM
//      sans ordinateur à soi. C'est l'écran de l'enseignant, pas du tableau.
//
// Les lettres sont celles de la migration 20261201170000 : or-15 A SISR,
// B SLAM, C hésite ; or-16 A pas du tout … D tout à fait ; or-14 C ou D =
// pas d'ordinateur à soi ; or-profil A SISR marqué … E SLAM marqué.

import { $, sb, nomDe, dateCourte } from './socle.js';
import { ligneNumeros } from './appel.js';
import { telechargerCsv } from './exporter.js';

var PROFILS = ["SISR marqué", "plutôt SISR", "mixte", "plutôt SLAM", "SLAM marqué"];
var CHOIX = { A: "SISR", B: "SLAM", C: "hésite" };
var CERT = { A: "pas du tout", B: "un peu", C: "assez", D: "tout à fait" };
// Le positionnement du semestre 1 (pos-*), déposé avec l'orientation : A = niveau 0 … E = niveau 4.
var COMPS_POS = [["web", "Web et applications"], ["data", "Données"],
                 ["devops", "DevOps : Git, CI/CD, conteneurs"], ["secu", "Sécurité et conformité"]];
var NIVEAUX = ["A", "B", "C", "D", "E"].map(function(l, i){ return [l, "niveau " + i]; });
function niveauPos(l){ return l ? l.charCodeAt(0) - 65 : null; }

// Le positionnement de la classe : une série de barres par compétence. Sans numéro.
function blocsPositionnement(d){
  var pos = d.positionnement || {};
  return COMPS_POS.filter(function(c){ return Object.keys(pos[c[0]] || {}).length; })
                  .map(function(c){ return barresOrientation("Positionnement · " + c[1], NIVEAUX, pos[c[0]]); });
}

// Relecture toutes les 20 s, tant que la carte est visible et qu'aucun détail
// n'y est ouvert (relire refermerait « Élève par élève » sous les yeux).
var classesOrientation = null, minuteurOrientation = null;
// Lien direct à afficher au tableau : …/portail-bts/#projeter-orientation ouvre
// la projection dès que la carte est chargée (session enseignante requise).
var veutProjo = /projeter-orientation/.test(location.hash);
function relireOrientation(){
  var carte = $("carte-orientation");
  if (!classesOrientation || !carte || carte.hidden || document.visibilityState !== "visible") return;
  if (projo || document.querySelector("#or-classes details[open]")) return;
  chargerOrientation(classesOrientation);
}

function chargerOrientation(classes){
  classesOrientation = classes;
  if (!minuteurOrientation) minuteurOrientation = setInterval(relireOrientation, 20000);
  var carte = $("carte-orientation"), z = $("or-classes");
  if (!carte || !z) return;
  if (!classes || !classes.length) { z.innerHTML = ""; carte.hidden = true; return; }

  // Les blocs se fabriquent hors de la page et remplacent l'ancien contenu
  // d'un coup : une relecture ne fait ni clignoter ni sauter la carte.
  var restant = classes.length, blocs = [];
  classes.forEach(function(c, i){
    sb.rpc("orientation_classe", { p_classe_id: Number(c.id) }).then(function(r){
      var d = (r && !r.error && r.data && r.data.ok) ? r.data : null;
      // Une séance 96 qui n'est pas l'orientation (le BTS2 en a une autre) n'a
      // pas de corrigé « or-profil » : on ne l'affiche pas.
      if (d && d.libelles && d.libelles["or-profil"]) {
        var bloc = document.createElement("div");
        bloc.className = "appel-classe";
        remplirOrientation(bloc, c, d);
        blocs[i] = bloc;
      }
    }).catch(function(){}).then(function(){
      if (--restant) return;
      var garder = blocs.filter(Boolean);
      z.innerHTML = "";
      garder.forEach(function(b){ z.appendChild(b); });
      carte.hidden = garder.length === 0;
      if (veutProjo && garder.length && !projo) {
        veutProjo = false;
        var c0 = classes.filter(function(c, i){ return blocs[i]; })[0];
        if (c0) projeterOrientation(c0, null);
      }
    });
  });
}

function nomOrientation(c, n){
  var nom = nomDe(c.code, n);
  return nom ? n + " " + nom : "n° " + n;
}

// Une barre par valeur, comme la connaissance — mais SANS les numéros.
function barresOrientation(titre, valeurs, compte){
  var z = document.createElement("div");
  z.className = "cn-q";
  var t = document.createElement("span");
  t.className = "cn-int";
  t.textContent = titre;
  z.appendChild(t);
  var total = valeurs.reduce(function(s, v){ return s + (Number(compte[v[0]]) || 0); }, 0);
  valeurs.forEach(function(v){
    var n = Number(compte[v[0]]) || 0;
    var ligne = document.createElement("div");
    ligne.className = "jalon";
    ligne.innerHTML = '<span class="jalon-n"></span><span class="jalon-b"></span><span></span>';
    ligne.querySelector(".jalon-n").textContent = String(n);
    ligne.querySelector(".jalon-b").style.width = total ? Math.round(n / total * 45) + "%" : "0";
    ligne.querySelector("span:last-child").textContent = v[1];
    z.appendChild(ligne);
  });
  return z;
}

// Pourquoi aller voir quelqu'un. Une raison par ligne, la plus forte d'abord.
function ecartsOrientation(e){
  var r = [], p = e.profil;
  if (e.choix === "A" && (p === "D" || p === "E")) r.push("a choisi SISR, profil " + PROFILS[p.charCodeAt(0) - 65]);
  if (e.choix === "B" && (p === "A" || p === "B")) r.push("a choisi SLAM, profil " + PROFILS[p.charCodeAt(0) - 65]);
  if ((e.choix === "B" || p === "D" || p === "E") && (e.ordi === "C" || e.ordi === "D"))
    r.push("penche SLAM sans ordinateur à lui à la maison");
  if (e.choix === "C") r.push("hésite");
  if (e.certitude === "A" || e.certitude === "B") r.push("peu sûr de son choix (" + CERT[e.certitude] + ")");
  var zeros = COMPS_POS.filter(function(c){ return e.pos && e.pos[c[0]] === "A"; }).length;
  if (zeros >= 2) r.push("positionnement : niveau 0 dans " + zeros + " compétences sur 4");
  return r;
}

function remplirOrientation(bloc, c, d){
  bloc.innerHTML = "";
  var h = document.createElement("h3");
  h.textContent = c.nom || c.code;
  bloc.appendChild(h);

  var eleves = d.eleves || [];
  var faits = eleves.filter(function(e){ return e.profil; });
  var compte = document.createElement("p");
  compte.className = "ac-compte";
  compte.innerHTML = "<b></b>";
  compte.querySelector("b").textContent = (d.deposes || 0) + " / " + (d.inscrits || 0) + " ont envoyé leur profil";
  bloc.appendChild(compte);

  var pj = document.createElement("button");
  pj.type = "button";
  pj.className = "btn-sec";
  pj.textContent = "Projeter la classe";
  pj.addEventListener("click", function(){ projeterOrientation(c, pj); });
  bloc.appendChild(pj);

  bloc.appendChild(ligneNumeros(c, eleves.filter(function(e){ return !e.profil; })
                                         .map(function(e){ return { numero: e.numero }; }),
                                "À relancer", "Tout le monde a envoyé."));
  if (!faits.length) return;

  // 1. Ce qui se projette.
  bloc.appendChild(barresOrientation("Profil calculé",
    PROFILS.map(function(l, i){ return [String.fromCharCode(65 + i), l]; }), d.profils || {}));
  bloc.appendChild(barresOrientation("Choix provisoire déclaré",
    [["A", "SISR"], ["B", "SLAM"], ["C", "j'hésite"]], d.choix || {}));
  blocsPositionnement(d).forEach(function(b){ bloc.appendChild(b); });

  // 2. Ce qui ne se projette pas.
  var aVoir = faits.map(function(e){ return { e: e, r: ecartsOrientation(e) }; })
                   .filter(function(x){ return x.r.length; });
  if (aVoir.length) {
    var s = document.createElement("div");
    s.className = "cn-sig";
    s.innerHTML = "<h4>À voir en entretien</h4><ul></ul>";
    aVoir.forEach(function(x){
      var li = document.createElement("li");
      var b = document.createElement("b");
      b.textContent = nomOrientation(c, x.e.numero);
      li.appendChild(b);
      li.appendChild(document.createTextNode(" — " + x.r.join(" ; ")));
      s.querySelector("ul").appendChild(li);
    });
    bloc.appendChild(s);
  }

  var lib = d.libelles || {};
  var det = document.createElement("details");
  det.innerHTML = "<summary>Élève par élève</summary>";
  var sc = document.createElement("div");
  sc.className = "scroll";
  sc.tabIndex = 0;
  sc.setAttribute("role", "region");
  sc.setAttribute("aria-label", "Orientation élève par élève");
  var t = document.createElement("table");
  t.innerHTML = "<thead><tr><th>Élève</th><th>Profil</th><th>Choix</th><th>Certitude</th>" +
                "<th>Niveaux W · D · O · S</th><th>Métier visé</th><th>Après le BTS</th><th>Le</th></tr></thead><tbody></tbody>";
  var lignesCsv = [["Classe", "Numéro", "Nom", "Profil", "Part SLAM", "Choix", "Certitude",
                    "Niv. web", "Niv. données", "Niv. DevOps", "Niv. sécurité", "Métier visé", "Après le BTS", "Ordinateur", "À voir", "Envoyé le"]];
  function libelleOrientation(cle, l){ var o = lib[cle] || []; return l ? (o[l.charCodeAt(0) - 65] || l) : ""; }
  function niveauxTexte(e){
    return COMPS_POS.map(function(c){ var n = niveauPos(e.pos && e.pos[c[0]]); return n === null ? "–" : String(n); }).join(" · ");
  }
  faits.forEach(function(e){
    var tr = document.createElement("tr");
    var cells = [nomOrientation(c, e.numero),
                 PROFILS[e.profil.charCodeAt(0) - 65] + (e.pct ? " · " + e.pct + " % SLAM" : ""),
                 CHOIX[e.choix] || "", CERT[e.certitude] || "", niveauxTexte(e),
                 libelleOrientation("or-13", e.metier), libelleOrientation("or-11", e.apres), e.le ? dateCourte(e.le) : ""];
    cells.forEach(function(v){ var td = document.createElement("td"); td.textContent = v; tr.appendChild(td); });
    t.querySelector("tbody").appendChild(tr);
    lignesCsv.push([c.code, e.numero, nomDe(c.code, e.numero) || "", PROFILS[e.profil.charCodeAt(0) - 65],
                    e.pct || "", CHOIX[e.choix] || "", CERT[e.certitude] || ""].concat(
                    COMPS_POS.map(function(c){ var n = niveauPos(e.pos && e.pos[c[0]]); return n === null ? "" : n; }),
                    [libelleOrientation("or-13", e.metier),
                    libelleOrientation("or-11", e.apres), libelleOrientation("or-14", e.ordi), ecartsOrientation(e).join(" ; "), e.le || ""]));
  });
  sc.appendChild(t);
  det.appendChild(sc);
  var b = document.createElement("button");
  b.type = "button";
  b.className = "btn-mini";
  b.textContent = "Télécharger en CSV";
  b.addEventListener("click", function(){ telechargerCsv("orientation-" + c.code + ".csv", lignesCsv); });
  det.appendChild(b);
  bloc.appendChild(det);
}

// L'écran projeté : les deux séries de barres et le compte, rien d'autre —
// aucun numéro, aucun nom, pas « À relancer » (une ligne de numéros au tableau
// désignerait ceux qui n'ont pas fini). Relu toutes les 15 s : les envois
// arrivent pendant qu'on regarde. Échap ou « Fermer » rendent la main.
var projo = null;

// Trois phrases lues au tableau, calculées des seules répartitions (aucun nom).
function analyseOrientation(d){
  var p = d.profils || {}, n = 0, slam = 0, sisr = 0, mixte = Number(p.C) || 0;
  ["A","B","C","D","E"].forEach(function(l){ n += Number(p[l]) || 0; });
  if (!n) return "";
  sisr = (Number(p.A) || 0) + (Number(p.B) || 0); slam = (Number(p.D) || 0) + (Number(p.E) || 0);
  var ch = d.choix || {}, hes = Number(ch.C) || 0;
  var phrases = [];
  phrases.push(slam + " penchent SLAM, " + sisr + " penchent SISR, " + mixte + " sont mixtes" +
               (hes ? " ; " + hes + " hésitent encore." : "."));
  var pos = d.positionnement || {}, pire = null, mieux = null;
  COMPS_POS.forEach(function(c){
    var r = pos[c[0]] || {}, tot = 0, som = 0;
    Object.keys(r).forEach(function(l){ var k = Number(r[l]) || 0; tot += k; som += k * (l.charCodeAt(0) - 65); });
    if (!tot) return;
    var moy = som / tot;
    if (!pire || moy < pire.m) pire = { c: c[1], m: moy };
    if (!mieux || moy > mieux.m) mieux = { c: c[1], m: moy };
  });
  if (pire && mieux && pire.c !== mieux.c)
    phrases.push("Positionnement : point fort du groupe, " + mieux.c.toLowerCase() + " (niveau moyen " + mieux.m.toFixed(1).replace(".", ",") +
                 " / 4) ; à reprendre en premier au semestre 2, " + pire.c.toLowerCase() + " (" + pire.m.toFixed(1).replace(".", ",") + " / 4).");
  phrases.push("Un profil n'est pas une décision : il se discute en entretien, et le choix se confirme au semestre 2.");
  return phrases.join(" ");
}
function projeterOrientation(c, depuis){
  fermerProjoOrientation();
  var z = document.createElement("div");
  z.setAttribute("role", "dialog");
  z.setAttribute("aria-modal", "true");
  z.setAttribute("aria-label", "Orientation SISR / SLAM, la classe");
  z.style.cssText = "position:fixed;inset:0;z-index:9999;overflow:auto;padding:4vh 6vw;" +
                    "background:var(--bg,#F6F4EF);color:var(--ink,#13233A);font-size:1.6rem";
  var f = document.createElement("button");
  f.type = "button";
  f.className = "btn-sec";
  f.textContent = "Fermer";
  f.style.cssText = "position:absolute;top:2vh;right:2vw";
  f.addEventListener("click", fermerProjoOrientation);
  var h = document.createElement("h2");
  h.textContent = "La classe : positionnement et profils SISR / SLAM";
  h.style.cssText = "font-size:2.6rem;margin:0 0 .3em";
  var compte = document.createElement("p");
  compte.style.cssText = "margin:0 0 1em;font-size:1.4rem";
  var corps = document.createElement("div");
  corps.style.cssText = "display:grid;gap:1rem 3rem;grid-template-columns:repeat(auto-fit,minmax(20rem,1fr))";
  var analyse = document.createElement("p");
  analyse.style.cssText = "margin:0 0 1.2em;font-size:1.35rem;max-width:70rem;line-height:1.5";
  z.appendChild(f); z.appendChild(h); z.appendChild(compte); z.appendChild(analyse); z.appendChild(corps);
  document.body.appendChild(z);
  function lireProjoOrientation(){
    sb.rpc("orientation_classe", { p_classe_id: Number(c.id) }).then(function(r){
      var d = (r && !r.error && r.data && r.data.ok) ? r.data : null;
      if (!d || !projo) return;
      compte.textContent = (d.deposes || 0) + " / " + (d.inscrits || 0) + " ont envoyé leur profil";
      analyse.textContent = analyseOrientation(d);
      corps.innerHTML = "";
      [barresOrientation("Profil calculé par le questionnaire",
         PROFILS.map(function(l, i){ return [String.fromCharCode(65 + i), l]; }), d.profils || {}),
       barresOrientation("Choix provisoire déclaré",
         [["A", "SISR"], ["B", "SLAM"], ["C", "j'hésite"]], d.choix || {})
      ].concat(blocsPositionnement(d)).forEach(function(b){
        b.style.borderTop = "0";
        b.querySelectorAll(".jalon").forEach(function(l){ l.style.fontSize = "1.25rem"; l.style.padding = ".15rem 0"; });
        b.querySelectorAll(".jalon-b").forEach(function(x){ x.style.height = ".9rem"; });
        b.querySelector(".cn-int").style.fontSize = "1.35rem";
        corps.appendChild(b);
      });
    });
  }
  function echapProjoOrientation(e){ if (e.key === "Escape") fermerProjoOrientation(); }
  document.addEventListener("keydown", echapProjoOrientation);
  projo = { z: z, depuis: depuis, echap: echapProjoOrientation, minuteur: setInterval(lireProjoOrientation, 15000) };
  lireProjoOrientation();
  f.focus();
}

function fermerProjoOrientation(){
  if (!projo) return;
  clearInterval(projo.minuteur);
  document.removeEventListener("keydown", projo.echap);
  projo.z.remove();
  if (projo.depuis) projo.depuis.focus();
  projo = null;
}

export { chargerOrientation, remplirOrientation, ecartsOrientation, projeterOrientation };
