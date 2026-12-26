document.addEventListener("DOMContentLoaded", () => {
  const main = document.querySelector("main");
  const buttons = document.querySelectorAll(".controls button[data-mode]");
  const toggleRatures = document.getElementById("toggle-ratures");

  buttons.forEach((btn) => {
    btn.addEventListener("click", () => {
      buttons.forEach((b) => b.classList.remove("active"));
      btn.classList.add("active");
      main.dataset.view = btn.dataset.mode;
    });
  });

  if (toggleRatures) {
    toggleRatures.addEventListener("change", () => {
      main.classList.toggle("hide-ratures", !toggleRatures.checked);
    });
  }
});
