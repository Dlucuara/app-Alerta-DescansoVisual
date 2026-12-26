// Shows one language: the one in the address (#es), else the browser's, else
// English.
const articles = [...document.querySelectorAll("article")];
document.documentElement.className = "one";

function pick() {
  const wanted = [location.hash.slice(1), ...navigator.languages.map((l) => l.slice(0, 2).toLowerCase())];
  const id = wanted.find((l) => articles.some((a) => a.id === l)) ?? "en";
  for (const a of articles) a.hidden = a.id !== id;
  for (const link of document.querySelectorAll("nav a")) {
    if (link.hash === `#${id}`) link.setAttribute("aria-current", "true");
    else link.removeAttribute("aria-current");
  }
  document.documentElement.lang = id;
  document.title = `${document.querySelector(`#${id} h1`).textContent} · Off Screen`;
  scrollTo(0, 0);
}

addEventListener("hashchange", pick);
pick();
