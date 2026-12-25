// Turnstile check before the app asks for a sign-in code (ADR 0012).
//
// The app opens this page with:
//   state  random text that goes back with the result, so the app knows the
//          answer is to its own question
//   to     where the result goes: "app" (Android, a link that opens the app)
//          or the port of the app on this computer (Windows)
//   lang   the app's language
// With "done" it only says that the check ended.

const texts = {
  en: {
    title: "Quick check", text: "This confirms that a person is asking for the code. It usually takes a few seconds.",
    doneTitle: "All set", done: "You can close this tab and go back to Off Screen.",
    back: "Back to Off Screen",
    failTitle: "The check did not work", fail: "Close this tab and ask for the code again in the app.",
    directTitle: "Open this page from the app", direct: "Off Screen opens it when you ask for a sign-in code.",
  },
  es: {
    title: "Una comprobación rápida", text: "Confirma que es una persona quien pide el código. Suele tardar unos segundos.",
    doneTitle: "Listo", done: "Puedes cerrar esta pestaña y volver a Off Screen.",
    back: "Volver a Off Screen",
    failTitle: "La comprobación no funcionó", fail: "Cierra esta pestaña y pide el código de nuevo en la app.",
    directTitle: "Abre esta página desde la app", direct: "Off Screen la abre cuando pides un código para entrar.",
  },
  pt: {
    title: "Uma verificação rápida", text: "Confirma que é uma pessoa quem pede o código. Costuma levar alguns segundos.",
    doneTitle: "Pronto", done: "Você pode fechar esta aba e voltar ao Off Screen.",
    back: "Voltar ao Off Screen",
    failTitle: "A verificação não funcionou", fail: "Feche esta aba e peça o código de novo no app.",
    directTitle: "Abra esta página pelo app", direct: "O Off Screen a abre quando você pede um código para entrar.",
  },
  fr: {
    title: "Une vérification rapide", text: "Elle confirme qu’une personne demande le code. Cela prend en général quelques secondes.",
    doneTitle: "C’est fait", done: "Vous pouvez fermer cet onglet et revenir à Off Screen.",
    back: "Revenir à Off Screen",
    failTitle: "La vérification n’a pas fonctionné", fail: "Fermez cet onglet et redemandez le code dans l’application.",
    directTitle: "Ouvrez cette page depuis l’application", direct: "Off Screen l’ouvre quand vous demandez un code de connexion.",
  },
  de: {
    title: "Eine kurze Prüfung", text: "Sie bestätigt, dass ein Mensch den Code anfordert. Das dauert meist nur wenige Sekunden.",
    doneTitle: "Fertig", done: "Du kannst diesen Tab schließen und zu Off Screen zurückkehren.",
    back: "Zurück zu Off Screen",
    failTitle: "Die Prüfung hat nicht funktioniert", fail: "Schließe diesen Tab und fordere den Code in der App erneut an.",
    directTitle: "Öffne diese Seite über die App", direct: "Off Screen öffnet sie, wenn du einen Anmeldecode anforderst.",
  },
  it: {
    title: "Un controllo rapido", text: "Conferma che è una persona a chiedere il codice. Di solito bastano pochi secondi.",
    doneTitle: "Fatto", done: "Puoi chiudere questa scheda e tornare a Off Screen.",
    back: "Torna a Off Screen",
    failTitle: "Il controllo non ha funzionato", fail: "Chiudi questa scheda e chiedi di nuovo il codice nell’app.",
    directTitle: "Apri questa pagina dall’app", direct: "Off Screen la apre quando chiedi un codice per accedere.",
  },
};

const params = new URLSearchParams(location.search);
const state = params.get("state") ?? "";
const to = params.get("to") ?? "";
const lang = Object.hasOwn(texts, params.get("lang")) ? params.get("lang") : "en";
const t = texts[lang];
const widget = document.getElementById("widget");

document.documentElement.lang = lang;

function show(title, text) {
  document.getElementById("title").textContent = title;
  document.getElementById("text").textContent = text;
}

/** The address that gives the app the result, or null if `to` is not one. */
function returnAddress(token) {
  const query = new URLSearchParams({ state, captcha: token });
  if (to === "app") return `com.dlucuara.descansovisual://captcha?${query}`;
  const port = /^\d{4,5}$/.test(to) ? Number(to) : 0;
  if (port < 1024 || port > 65535) return null;
  return `http://127.0.0.1:${port}/captcha?${query}`;
}

function finish(token) {
  const address = returnAddress(token);
  if (to === "app") {
    // Browsers may block opening an app without a tap: offer the button too.
    const back = document.getElementById("back");
    back.href = address;
    back.textContent = t.back;
    back.hidden = false;
    widget.remove();
    show(t.doneTitle, "");
  }
  location.replace(address);
}

function fail() {
  widget.remove();
  show(t.failTitle, t.fail);
}

const ready = /^[\w-]{16,128}$/.test(state) && returnAddress("") !== null;
if (params.has("done")) {
  show(t.doneTitle, t.done);
} else if (!ready) {
  show(t.directTitle, t.direct);
} else {
  show(t.title, t.text);
  window.onTurnstile = () => turnstile.render(widget, {
    sitekey: widget.dataset.sitekey,
    theme: "dark",
    language: lang,
    callback: finish,
    "error-callback": () => { fail(); return true; },
    "unsupported-callback": fail,
  });
  const script = document.createElement("script");
  script.src = "https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit&onload=onTurnstile";
  script.onerror = fail;
  document.head.append(script);
}
