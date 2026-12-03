// ── Le tableau de bord (03/12/2026) ──────────────────────────────────────
//
// La page d'accueil de l'espace enseignant. Avant elle, aucun écran ne
// répondait à « comment va cette classe ? » : les chiffres existaient, mais
// éparpillés dans une trentaine de cartes rangées par moment (En cours,
// Préparer, Bilan), souvent repliées. Ici, une classe, quatre questions :
//
//   · VIENNENT-ILS ?      la présence aux appels, séance par séance, et qui
//                         décroche (absent aux deux derniers appels) ;
//   · COMPRENNENT-ILS ?   la réussite aux questions des séances de cours, et
//                         les notions les moins acquises, question par question ;
//   · QUI FAUT-IL VOIR ?  une liste unique, toutes causes confondues ;
//   · ONT-ILS RÉPONDU ?   chaque enquête (rentrée, stage, orientation) avec son
//                         taux de réponse et le chemin vers ses résultats.
//
// Rien n'est calculé en base pour cette page : elle relit ce que les autres
// cartes lisent déjà (carnet_classe, eleves_a_suivre, orientation_classe) et
// les réponses brutes, que la politique de lecture réserve à l'enseignant.
//
// Deux définitions comptent, et elles sont écrites sur la page :
//   · un élève ACTIF a au moins une réponse enregistrée, n'importe où. Les
//     comptes jamais utilisés (élèves partis, comptes non distribués) sont
//     comptés à part : les laisser dans les taux ferait baisser la présence
//     de 6 points pour deux départs.
//   · une SÉANCE TENUE est un jour d'appel où au moins un quart des élèves
//     actifs (et au moins trois) ont répondu : une question d'appel créée un
//     jour sans cours, où deux élèves ont ouvert le portail chez eux, ne doit
//     pas peser comme une classe entière absente.
//
// Et une distinction, pour que la liste « à voir » reste une liste d'action :
//   · PRIORITAIRE : absences répétées, séances sans réponse, réussite sous
//     50 % ou en chute — ce qui demande d'aller voir l'élève cette semaine ;
//   · À SURVEILLER : « perdu » à l'appel, écarts d'orientation — ce qui se
//     garde en tête pour le prochain entretien.

import { sb, $, suivi, erreur, nomDe, prenomSeul, classesReelles } from './socle.js';
import { ouvrirFiche } from './fiche.js';
import { ouvrirOnglet } from './navigation.js';
import { ecartsOrientation } from './orientation.js';
import { telechargerCsv } from './exporter.js';

var classes = [];
var classeCourante = null;
var dernier = null;          // les données de la dernière lecture, pour le CSV
var jeton = 0;               // une lecture plus récente annule l'affichage d'une plus ancienne

var ENQUETES = [
  { numero: 98, nom: "Faisons connaissance", carte: "carte-connaissance" },
  { numero: 97, nom: "Recherche de stage", carte: "carte-stage" },
  { numero: 96, nom: "Orientation SISR / SLAM", carte: "carte-orientation" }
];

// ── Lire par pages ─────────────────────────────────────────────────────────
// Supabase rend au plus 1 000 lignes par requête, sans le dire. Une classe de
// 31 élèves sur huit séances dépasse ce plafond : sans pagination, les
// dernières séances disparaîtraient en silence des taux.
function toutLire(fabrique){
  var pas = 1000, tout = [];
  function page(debut){
    return fabrique().range(debut, debut + pas - 1).then(function(r){
      if (r.error) throw r.error;
      tout = tout.concat(r.data || []);
      return (r.data || []).length === pas ? page(debut + pas) : tout;
    });
  }
  return page(0);
}

function pct(a, b){ return b ? Math.round(100 * a / b) : null; }
function fmtPct(v){ return v === null || v === undefined ? "—" : v + " %"; }
function jourCourt(iso){
  var p = String(iso).split("-");
  return p.length === 3 ? p[2] + "/" + p[1] : iso;
}
function codeDe(id){
  var c = classes.filter(function(x){ return String(x.id) === String(id); })[0];
  return c ? c.code : "";
}
function nomLocal(numero){
  var n = nomDe(codeDe(classeCourante), numero);
  return n ? prenomSeul(n) : "";
}

// ── Charger une classe ─────────────────────────────────────────────────────
function lire(classeId){
  var id = Number(classeId);
  return Promise.all([
    sb.rpc("carnet_classe", { p_classe_id: id }),
    sb.rpc("eleves_a_suivre", { p_classe_id: id }),
    sb.from("eleves").select("id,numero,avatar").eq("classe_id", id),
    sb.from("seances").select("id,numero,titre,nature,demarree_le,ouverte").eq("classe_id", id).order("numero")
  ]).then(function(rr){
    rr.forEach(function(r){ if (r.error) throw r.error; });
    var carnet = rr[0].data || {}, aSuivre = rr[1].data || {};
    if (carnet.ok === false) throw new Error("La base refuse la lecture du carnet (" + (carnet.motif || "refus") + ").");
    var eleves = (rr[2].data || []).filter(function(e){ return e.numero !== "99"; });
    var seances = rr[3].data || [];
    var appel = seances.filter(function(s){ return s.numero === 99; })[0];
    var cours = (carnet.seances || []).filter(function(s){ return s.nature !== "projet"; });
    var enq = seances.filter(function(s){ return s.numero >= 96 && s.numero <= 98; });
    var orient = seances.filter(function(s){ return s.numero === 96; })[0];

    return Promise.all([
      appel ? toutLire(function(){
        return sb.from("reponses").select("eleve_id,question,reponse")
          .eq("seance_id", appel.id).order("updated_at");
      }) : Promise.resolve([]),
      cours.length ? toutLire(function(){
        return sb.from("reponses").select("eleve_id,seance_id,question,correct")
          .in("seance_id", cours.map(function(s){ return s.id; }))
          .not("correct", "is", null).order("updated_at");
      }) : Promise.resolve([]),
      cours.length ? toutLire(function(){
        return sb.from("corriges").select("seance_id,question,intitule")
          .in("seance_id", cours.map(function(s){ return s.id; })).order("seance_id");
      }) : Promise.resolve([]),
      enq.length ? toutLire(function(){
        return sb.from("reponses").select("eleve_id,seance_id,updated_at")
          .in("seance_id", enq.map(function(s){ return s.id; })).order("updated_at");
      }) : Promise.resolve([]),
      orient ? sb.rpc("orientation_classe", { p_classe_id: id }) : Promise.resolve({ data: null })
    ]).then(function(r2){
      return {
        carnet: carnet, aSuivre: aSuivre, eleves: eleves, seances: seances,
        appels: r2[0], reponsesCours: r2[1], corriges: r2[2], reponsesEnq: r2[3],
        orientation: r2[4] && r2[4].data && r2[4].data.ok ? r2[4].data : null,
        enquetes: enq, cours: cours
      };
    });
  });
}

// ── Les calculs ────────────────────────────────────────────────────────────
// Séparés de l'affichage pour être relus (et essayés) seuls.
function calculer(d){
  // Actif : présent à au moins un appel, une case au carnet, ou une réponse
  // à une enquête. Le carnet porte déjà les deux premiers, calculés en base.
  var actifSet = {}, carnetNum = {};
  (d.carnet.eleves || []).forEach(function(e){
    if (e.presents > 0 || Object.keys(e.cases || {}).length) carnetNum[e.numero] = true;
  });
  d.eleves.forEach(function(e){ if (carnetNum[e.numero]) actifSet[e.id] = true; });
  d.reponsesEnq.forEach(function(r){ actifSet[r.eleve_id] = true; });
  var eleves = d.eleves.slice().sort(function(a, b){ return a.numero.localeCompare(b.numero); });
  var actifs = eleves.filter(function(e){ return actifSet[e.id]; });
  var inactifs = eleves.filter(function(e){ return !actifSet[e.id]; });
  var parId = {};
  eleves.forEach(function(e){ parId[e.id] = e; });

  // Présence : un jour d'appel = une question appel-AAAA-MM-JJ.
  var jours = {}, humeurs = {};
  d.appels.forEach(function(r){
    var m = /^(appel|humeur)-(\d{4}-\d{2}-\d{2})$/.exec(r.question);
    if (!m || !actifSet[r.eleve_id]) return;
    if (m[1] === "appel") (jours[m[2]] = jours[m[2]] || {})[r.eleve_id] = true;
    else (humeurs[r.eleve_id] = humeurs[r.eleve_id] || {})[m[2]] = r.reponse;
  });
  var plancher = Math.max(3, Math.ceil(actifs.length / 4));
  var dates = Object.keys(jours).filter(function(j){ return Object.keys(jours[j]).length >= plancher; }).sort();
  var presence = dates.map(function(j){
    var n = Object.keys(jours[j]).length;
    return { jour: j, presents: n, effectif: actifs.length, taux: pct(n, actifs.length) };
  });
  function moyenne(l){ return l.length ? Math.round(l.reduce(function(s, x){ return s + x.taux; }, 0) / l.length) : null; }
  var p4 = moyenne(presence.slice(-4)), p4avant = moyenne(presence.slice(-8, -4));
  var deux = dates.slice(-2);
  var decrocheurs = deux.length === 2 ? actifs.filter(function(e){
    return !jours[deux[0]][e.id] && !jours[deux[1]][e.id];
  }) : [];

  // Réussite : les cases du carnet, séance de cours par séance de cours.
  var parEleve = {};
  (d.carnet.eleves || []).forEach(function(e){ parEleve[e.numero] = e; });
  var reussite = d.cours.map(function(s){
    var ok = 0, ev = 0, rep = 0;
    actifs.forEach(function(e){
      var c = parEleve[e.numero] && parEleve[e.numero].cases && parEleve[e.numero].cases[s.id];
      if (c && c.ev) { ok += c.ok; ev += c.ev; rep++; }
    });
    return { id: s.id, numero: s.numero, titre: s.titre, taux: pct(ok, ev), repondants: rep };
  }).filter(function(s){ return s.taux !== null; });
  var totOk = 0, totEv = 0;
  actifs.forEach(function(e){
    var cs = (parEleve[e.numero] || {}).cases || {};
    d.cours.forEach(function(s){ var c = cs[s.id]; if (c) { totOk += c.ok; totEv += c.ev; } });
  });
  var reussiteMoy = pct(totOk, totEv);
  var derniereReussite = reussite.length ? reussite[reussite.length - 1] : null;

  // Les notions : une question = une notion, au moins cinq réponses notées.
  var intitules = {};
  d.corriges.forEach(function(c){ intitules[c.seance_id + "|" + c.question] = c.intitule; });
  var seanceDe = {};
  d.cours.forEach(function(s){ seanceDe[s.id] = s; });
  var q = {};
  d.reponsesCours.forEach(function(r){
    if (!actifSet[r.eleve_id] || /^(pre|appel|humeur)-/.test(r.question)) return;
    var k = r.seance_id + "|" + r.question;
    var x = q[k] = q[k] || { seance_id: r.seance_id, question: r.question, ok: 0, n: 0 };
    x.n++; if (r.correct) x.ok++;
  });
  var notions = Object.keys(q).map(function(k){
    var x = q[k], s = seanceDe[x.seance_id] || {};
    return { seance: s.numero, titreSeance: s.titre, question: x.question,
             intitule: intitules[k] || x.question, n: x.n, taux: pct(x.ok, x.n) };
  }).filter(function(x){ return x.n >= 5; })
    .sort(function(a, b){ return a.taux - b.taux || b.n - a.n; });

  // Les élèves à voir : toutes causes, une ligne par élève.
  var avoir = {};
  function ajouter(e, raison, poids){
    if (!e) return;
    var x = avoir[e.id] = avoir[e.id] || { eleve: e, raisons: [], poids: 0, prio: 0 };
    if (x.raisons.indexOf(raison) < 0) { x.raisons.push(raison); x.poids += poids; }
    if (poids >= 2) x.prio = 1;
  }
  (d.aSuivre.eleves || []).forEach(function(s){
    var e = parId[s.eleve_id];
    if (!e || !actifSet[e.id]) return;
    (s.raisons || []).forEach(function(r){ ajouter(e, r, 2); });
  });
  actifs.forEach(function(e){
    var cs = (parEleve[e.numero] || {}).cases || {}, ok = 0, ev = 0;
    d.cours.forEach(function(s){ var c = cs[s.id]; if (c) { ok += c.ok; ev += c.ev; } });
    var t = pct(ok, ev);
    if (ev >= 10 && t < 50) ajouter(e, "réussite " + t + " % aux questions de cours", 2);
    var h = humeurs[e.id] || {};
    var perdu = dates.slice(-4).filter(function(j){ return h[j] === "D"; }).length;
    if (perdu >= 2) ajouter(e, "« perdu » à " + perdu + " des 4 derniers appels", 1);
    else if (dates.length && h[dates[dates.length - 1]] === "D") ajouter(e, "« perdu » au dernier appel", 1);
  });
  if (d.orientation) {
    var parNum = {};
    eleves.forEach(function(e){ parNum[e.numero] = e; });
    (d.orientation.eleves || []).forEach(function(o){
      if (!o.profil) return;
      ecartsOrientation(o).forEach(function(r){ ajouter(parNum[o.numero], "orientation : " + r, 1); });
    });
  }
  var liste = Object.keys(avoir).map(function(k){
    var x = avoir[k], e = x.eleve, cs = (parEleve[e.numero] || {}).cases || {}, ok = 0, ev = 0;
    d.cours.forEach(function(s){ var c = cs[s.id]; if (c) { ok += c.ok; ev += c.ev; } });
    var pres = dates.filter(function(j){ return jours[j][e.id]; }).length;
    return { eleve: e, raisons: x.raisons, poids: x.poids, prioritaire: x.prio, reussite: pct(ok, ev),
             presences: pres, appels: dates.length };
  }).sort(function(a, b){
    return (b.prioritaire - a.prioritaire) || b.poids - a.poids || a.eleve.numero.localeCompare(b.eleve.numero);
  });

  // Les enquêtes : qui a répondu, quand pour la dernière fois.
  var enquetes = ENQUETES.map(function(def){
    var s = d.enquetes.filter(function(x){ return x.numero === def.numero; })[0];
    if (!s) return null;
    var qui = {}, der = null;
    d.reponsesEnq.forEach(function(r){
      if (r.seance_id !== s.id || !parId[r.eleve_id]) return;
      qui[r.eleve_id] = true;
      if (!der || r.updated_at > der) der = r.updated_at;
    });
    var n = Object.keys(qui).length;
    // Une enquête fermée et sans aucune réponse n'a pas été posée à cette
    // classe : l'afficher à 0 % se lirait comme un échec.
    if (!n && !s.ouverte) return null;
    var manquent = actifs.filter(function(e){ return !qui[e.id]; }).map(function(e){ return e.numero; });
    return { def: def, repondu: n, effectif: actifs.length, taux: pct(n, actifs.length),
             derniere: der, manquent: manquent };
  }).filter(Boolean);

  return {
    effectif: eleves.length, actifs: actifs.length, inactifs: inactifs,
    presence: presence, p4: p4, p4avant: p4avant, decrocheurs: decrocheurs,
    reussite: reussite, reussiteMoy: reussiteMoy, derniereReussite: derniereReussite,
    notions: notions, avoir: liste, enquetes: enquetes
  };
}

// ── Afficher ───────────────────────────────────────────────────────────────
function el(tag, cls, txt){
  var x = document.createElement(tag);
  if (cls) x.className = cls;
  if (txt !== undefined && txt !== null) x.textContent = txt;
  return x;
}

function tuile(libelle, valeur, detail, ton, cible){
  var t = el(cible ? "button" : "div", "tb-kpi" + (ton ? " tb-" + ton : ""));
  if (cible) { t.type = "button"; t.addEventListener("click", cible); }
  t.appendChild(el("span", "tb-kpi-l", libelle));
  t.appendChild(el("span", "tb-kpi-v", valeur));
  if (detail) t.appendChild(el("span", "tb-kpi-d", detail));
  return t;
}

function ecart(a, b){
  if (a === null || b === null) return "";
  var d = a - b;
  return (d > 0 ? "+" : d < 0 ? "−" : "±") + Math.abs(d) + " pts vs les 4 précédentes";
}

// Un histogramme en barres verticales, en SVG, sans bibliothèque : chaque
// barre porte sa valeur écrite (lisible sur un téléphone et sur une capture),
// un <title> pour le survol, et le graphe entier un aria-label.
function barres(zone, points, opts){
  zone.innerHTML = "";
  if (!points.length) { zone.appendChild(el("p", "hint tb-vide", opts.vide)); return; }
  var ns = "http://www.w3.org/2000/svg";
  var W = Math.max(zone.clientWidth || 480, 260), H = 190, bas = 34, haut = 18, g = 30;
  var svg = document.createElementNS(ns, "svg");
  svg.setAttribute("viewBox", "0 0 " + W + " " + H);
  svg.setAttribute("width", "100%");
  svg.setAttribute("role", "img");
  svg.setAttribute("aria-label", opts.aria + " : " + points.map(function(p){ return p.label + " " + p.taux + " %"; }).join(", "));
  svg.classList.add("tb-svg");
  var hUtile = H - bas - haut, larg = (W - g) / points.length;
  [0, 50, 100].forEach(function(v){
    var y = haut + hUtile * (1 - v / 100);
    var l = document.createElementNS(ns, "line");
    l.setAttribute("x1", g); l.setAttribute("x2", W); l.setAttribute("y1", y); l.setAttribute("y2", y);
    l.setAttribute("class", "tb-grille-l");
    svg.appendChild(l);
    var t = document.createElementNS(ns, "text");
    t.setAttribute("x", g - 6); t.setAttribute("y", y + 4); t.setAttribute("text-anchor", "end");
    t.setAttribute("class", "tb-axe"); t.textContent = v + "%";
    svg.appendChild(t);
  });
  if (opts.seuil) {
    var ys = haut + hUtile * (1 - opts.seuil / 100);
    var s = document.createElementNS(ns, "line");
    s.setAttribute("x1", g); s.setAttribute("x2", W); s.setAttribute("y1", ys); s.setAttribute("y2", ys);
    s.setAttribute("class", "tb-seuil");
    svg.appendChild(s);
  }
  var pasLabel = Math.ceil(points.length / Math.max(1, Math.floor((W - g) / 52)));
  points.forEach(function(p, i){
    var bw = Math.min(46, larg * 0.7), x = g + i * larg + (larg - bw) / 2;
    var h = hUtile * (p.taux || 0) / 100, y = haut + hUtile - h;
    var r = document.createElementNS(ns, "rect");
    r.setAttribute("x", x); r.setAttribute("y", y); r.setAttribute("width", bw);
    r.setAttribute("height", Math.max(1, h)); r.setAttribute("rx", 3);
    r.setAttribute("class", "tb-barre" + (opts.seuil && p.taux < opts.seuil ? " tb-sous" : ""));
    var ti = document.createElementNS(ns, "title");
    ti.textContent = p.titre || (p.label + " : " + p.taux + " %");
    r.appendChild(ti);
    svg.appendChild(r);
    var v = document.createElementNS(ns, "text");
    v.setAttribute("x", x + bw / 2); v.setAttribute("y", y - 5); v.setAttribute("text-anchor", "middle");
    v.setAttribute("class", "tb-val"); v.textContent = p.taux;
    svg.appendChild(v);
    if ((points.length - 1 - i) % pasLabel === 0) {   // la dernière toujours, puis à pas régulier
      var lb = document.createElementNS(ns, "text");
      lb.setAttribute("x", x + bw / 2); lb.setAttribute("y", H - bas + 18); lb.setAttribute("text-anchor", "middle");
      lb.setAttribute("class", "tb-axe"); lb.textContent = p.label;
      svg.appendChild(lb);
    }
  });
  zone.appendChild(svg);
}

function rendre(c){
  dernier = c;
  var k = $("tb-kpis");
  k.innerHTML = "";
  k.appendChild(tuile("Présence", fmtPct(c.p4), "4 dernières séances · " + (ecart(c.p4, c.p4avant) || c.presence.length + " séances tenues"),
    c.p4 !== null && c.p4 < 75 ? "alerte" : null));
  k.appendChild(tuile("Réussite aux questions", fmtPct(c.reussiteMoy),
    c.derniereReussite ? "dernière séance (S" + c.derniereReussite.numero + ") : " + c.derniereReussite.taux + " %"
                       : "aucune séance de cours notée (projets : voir Suivi des classes)",
    c.reussiteMoy !== null && c.reussiteMoy < 60 ? "alerte" : null));
  var nPrio = c.avoir.filter(function(x){ return x.prioritaire; }).length;
  k.appendChild(tuile("Élèves à voir", String(nPrio),
    "prioritaires" + (c.avoir.length > nPrio ? " · + " + (c.avoir.length - nPrio) + " à surveiller" : "") + " · voir la liste",
    nPrio ? "signal" : "ok", function(){ var z = $("tb-avoir-carte"); if (z) z.scrollIntoView({ behavior: "smooth" }); }));
  k.appendChild(tuile("Décrochage", String(c.decrocheurs.length),
    c.decrocheurs.length ? "absents aux 2 derniers appels : " + c.decrocheurs.map(function(e){ return e.numero; }).join(", ") : "personne n'a manqué les 2 derniers appels",
    c.decrocheurs.length ? "alerte" : "ok"));
  k.appendChild(tuile("Élèves actifs", c.actifs + " / " + c.effectif,
    c.inactifs.length ? "jamais connectés : " + c.inactifs.map(function(e){ return e.numero; }).join(", ") : "tous les comptes ont servi", null));

  barres($("tb-presence"), c.presence.map(function(p){
    return { label: jourCourt(p.jour), taux: p.taux, titre: p.jour.split("-").reverse().join("/") + " : " + p.presents + " présents sur " + p.effectif };
  }), { aria: "Taux de présence par séance", seuil: 75, vide: "Aucun appel enregistré pour cette classe." });
  barres($("tb-reussite"), c.reussite.map(function(s){
    return { label: "S" + s.numero, taux: s.taux, titre: "Séance " + s.numero + " — " + s.titre + " : " + s.taux + " % (" + s.repondants + " répondants)" };
  }), { aria: "Taux de réussite par séance", seuil: 60, vide: "Aucune séance de cours notée pour l'instant." });

  // Élèves à voir
  var t = $("tb-avoir");
  t.innerHTML = "<thead><tr><th>N°</th><th>Élève</th><th>Niveau</th><th>Présence</th><th>Réussite</th><th>Pourquoi</th></tr></thead>";
  var tb = el("tbody");
  $("tb-avoir-n").textContent = nPrio + " prioritaires · " + (c.avoir.length - nPrio) + " à surveiller";
  if (!c.avoir.length) {
    var tr0 = el("tr"), td0 = el("td", "hint", "Personne à signaler sur les critères ci-dessous.");
    td0.colSpan = 6; tr0.appendChild(td0); tb.appendChild(tr0);
  }
  c.avoir.forEach(function(x){
    var tr = el("tr", "tb-ligne");
    tr.tabIndex = 0;
    tr.setAttribute("aria-label", "Ouvrir la fiche de l'élève " + x.eleve.numero);
    tr.appendChild(el("td", "num", x.eleve.numero));
    tr.appendChild(el("td", null, (x.eleve.avatar || "") + " " + (nomLocal(x.eleve.numero) || "")));
    var niv = el("td"); niv.appendChild(el("span", "badge " + (x.prioritaire ? "tb-prio" : "neutre"), x.prioritaire ? "prioritaire" : "à surveiller"));
    tr.appendChild(niv);
    tr.appendChild(el("td", "num", x.appels ? x.presences + "/" + x.appels : "—"));
    tr.appendChild(el("td", "num" + (x.reussite !== null && x.reussite < 50 ? " tb-bas" : ""), fmtPct(x.reussite)));
    var r = el("td", "tb-raisons");
    x.raisons.forEach(function(s){ r.appendChild(el("span", "tb-raison", s)); });
    tr.appendChild(r);
    var ouvrir = function(){ ouvrirFiche({ id: x.eleve.id, numero: x.eleve.numero, classeId: classeCourante }); };
    tr.addEventListener("click", ouvrir);
    tr.addEventListener("keydown", function(e){ if (e.key === "Enter" || e.key === " ") { e.preventDefault(); ouvrir(); } });
    tb.appendChild(tr);
  });
  t.appendChild(tb);

  // Notions
  var tn = $("tb-notions");
  tn.innerHTML = "<thead><tr><th>Séance</th><th>Question</th><th>Réussite</th><th>Réponses</th></tr></thead>";
  var tbn = el("tbody");
  var lesMoins = c.notions.slice(0, 8);
  if (!lesMoins.length) {
    var trn = el("tr"), tdn = el("td", "hint", "Pas encore assez de réponses notées.");
    tdn.colSpan = 4; trn.appendChild(tdn); tbn.appendChild(trn);
  }
  lesMoins.forEach(function(n){
    var tr = el("tr");
    tr.appendChild(el("td", "num", "S" + n.seance));
    tr.appendChild(el("td", null, n.intitule));
    var td = el("td", "num");
    var j = el("span", "tb-jauge"); var b = el("i"); b.style.width = (n.taux || 0) + "%"; j.appendChild(b);
    td.appendChild(j); td.appendChild(el("span", n.taux < 50 ? "tb-bas" : null, " " + n.taux + " %"));
    tr.appendChild(td);
    tr.appendChild(el("td", "num", String(n.n)));
    tbn.appendChild(tr);
  });
  tn.appendChild(tbn);

  // Enquêtes
  var ze = $("tb-enquetes");
  ze.innerHTML = "";
  if (!c.enquetes.length) ze.appendChild(el("p", "hint", "Aucune enquête ouverte pour cette classe."));
  c.enquetes.forEach(function(x){
    var b = el("div", "tb-enq-l");
    b.appendChild(el("span", "tb-enq-nom", x.def.nom));
    var j = el("span", "tb-jauge tb-jauge-l"); var i = el("i"); i.style.width = (x.taux || 0) + "%"; j.appendChild(i);
    b.appendChild(j);
    b.appendChild(el("span", "tb-enq-n", x.repondu + " / " + x.effectif + " (" + fmtPct(x.taux) + ")"));
    b.appendChild(el("span", "tb-enq-d hint", x.manquent.length && x.manquent.length <= 12
      ? "manquent : " + x.manquent.join(", ")
      : (x.derniere ? "dernière réponse le " + new Date(x.derniere).toLocaleDateString("fr-FR") : "aucune réponse")));
    var v = el("button", "btn btn-sec tb-enq-b", "Voir les résultats");
    v.type = "button";
    v.addEventListener("click", function(){ allerEnquete(x.def.carte); });
    b.appendChild(v);
    ze.appendChild(b);
  });

  var maj = $("tb-maj");
  if (maj) maj.textContent = "Mis à jour à " + new Date().toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit" });
}

function allerEnquete(idCarte){
  ouvrirOnglet("enquetes");
  var carte = $(idCarte);
  if (!carte) return;
  if (carte.tagName === "DETAILS") carte.open = true;
  setTimeout(function(){ carte.scrollIntoView({ behavior: "smooth", block: "start" }); }, 30);
}

function actualiser(){
  if (!classeCourante) return Promise.resolve();
  var mon = ++jeton;
  erreur("err-tb", "");
  $("volet-accueil").setAttribute("aria-busy", "true");
  return lire(classeCourante).then(function(d){
    if (mon !== jeton) return;
    rendre(calculer(d));
  }).catch(function(e){
    if (mon !== jeton) return;
    erreur("err-tb", "Lecture impossible : " + String((e && e.message) || e).replace(/[<>&]/g, ""));
  }).then(function(){
    if (mon === jeton) $("volet-accueil").removeAttribute("aria-busy");
  });
}

function exporter(){
  if (!dernier) return;
  var l = [["Numéro", "Prénom (local)", "Niveau", "Présence", "Réussite %", "Raisons"]];
  dernier.avoir.forEach(function(x){
    l.push([x.eleve.numero, nomLocal(x.eleve.numero), x.prioritaire ? "prioritaire" : "à surveiller", x.appels ? x.presences + "/" + x.appels : "",
            x.reussite === null ? "" : x.reussite, x.raisons.join(" ; ")]);
  });
  telechargerCsv("eleves-a-voir-" + codeDe(classeCourante) + ".csv", l);
}

function chargerTableau(liste){
  classes = classesReelles(liste || suivi.classesConnues || []);
  var sel = $("tb-classe");
  if (!sel) return;
  var avant = sel.value;
  sel.innerHTML = "";
  classes.forEach(function(c){
    var o = document.createElement("option");
    o.value = c.id; o.textContent = c.nom || c.code;
    sel.appendChild(o);
  });
  var memo = null;
  try { memo = localStorage.getItem("tdc-tb-classe"); } catch (e) {}
  var choix = [avant, memo].filter(function(v){
    return v && classes.some(function(c){ return String(c.id) === String(v); });
  })[0] || (classes[0] && classes[0].id);
  if (!choix) { erreur("err-tb", "Aucune classe à afficher."); return; }
  sel.value = choix;
  classeCourante = String(choix);
  actualiser();
}

(function brancher(){
  var sel = $("tb-classe");
  if (sel) sel.addEventListener("change", function(){
    classeCourante = sel.value;
    try { localStorage.setItem("tdc-tb-classe", sel.value); } catch (e) {}
    actualiser();
  });
  var b = $("b-tb-maj");
  if (b) b.addEventListener("click", actualiser);
  var x = $("b-tb-csv");
  if (x) x.addEventListener("click", exporter);
  // Redessiner les graphes quand la largeur change (rotation du téléphone,
  // menu replié) : un SVG dessiné à 900 px reste lisible, pas à 360.
  var t = null;
  window.addEventListener("resize", function(){
    clearTimeout(t);
    t = setTimeout(function(){ if (dernier && !$("volet-accueil").hidden) rendre(dernier); }, 200);
  });
})();

export { chargerTableau, actualiser as actualiserTableau, calculer as calculerTableau, rendre as rendreTableau };
