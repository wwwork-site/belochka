// Check once on launch, before the user starts a run. Never interrupt play.
(() => {
  const here = new URL(location.href);
  if (here.searchParams.has("ar_build")) {
    here.searchParams.delete("ar_build");
    history.replaceState(null, "", here);
    return;
  }
  const current = "__AR_BUILD__";
  const manifest = new URL("version.json", here);
  manifest.searchParams.set("check", String(Date.now()));
  fetch(manifest, {cache: "no-store"}).then(r => r.ok ? r.json() : null).then(data => {
    const id = data?.version?.split(" ").pop();
    if (!/^[a-f0-9]{12}$/.test(id) || id === current) return;
    if (performance.now() > 4000 || navigator.userActivation?.hasBeenActive) return;
    here.searchParams.set("ar_build", id);
    location.replace(here);
  }).catch(() => {});
})();
