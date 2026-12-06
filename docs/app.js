(() => {
  const hudKeys = document.getElementById("hud-keys");
  const hudBind = document.getElementById("hud-bind");
  const hudBindText = document.getElementById("hud-bind-text");
  const hudTrail = document.getElementById("hud-trail");
  const autoDemoBtn = document.getElementById("auto-demo-btn");
  const presetButtons = Array.from(document.querySelectorAll(".chip[data-combo]"));

  const sampleBinds = {
    "⌘+K": "Command Palette",
    "⇧+⌘+P": "All Commands",
    "⌘+⇧+P": "All Commands",
    "⌘+Space": "Spotlight",
    "⌃+C": "Interrupt",
    "W": "Move Forward",
    "A": "Move Left",
    "S": "Move Back",
    "D": "Move Right",
    "Space": "Jump / Confirm"
  };

  const demoSequence = [
    { combo: "⌘+K", label: "Command Palette" },
    { combo: "⌘+⇧+P", label: "All Commands" },
    { combo: "W", label: "Move Forward" },
    { combo: "Space", label: "Jump / Confirm" },
    { combo: "⌃+C", label: "Interrupt" }
  ];

  let trail = ["⌘+K", "W", "Space"];
  let autoDemo = true;
  let demoIndex = 0;
  let demoTimer = null;

  const modSymbols = new Set(["⌃", "⌥", "⇧", "⌘", "fn"]);

  function renderHUD(combo, bindLabel) {
    const parts = combo.split("+").filter(Boolean);
    hudKeys.innerHTML = "";

    parts.forEach((part, idx) => {
      const cap = document.createElement("span");
      cap.className = modSymbols.has(part) ? "keycap mod" : "keycap";
      cap.textContent = part;
      hudKeys.appendChild(cap);

      if (idx < parts.length - 1) {
        const plus = document.createElement("span");
        plus.className = "plus";
        plus.textContent = "+";
        hudKeys.appendChild(plus);
      }
    });

    if (bindLabel) {
      hudBindText.textContent = bindLabel;
      hudBind.classList.remove("hidden");
    } else {
      hudBind.classList.add("hidden");
    }

    trail = [combo, ...trail.filter((item, i) => !(i === 0 && item === combo))].slice(0, 4);
    hudTrail.innerHTML = "";
    trail.forEach((item) => {
      const pill = document.createElement("span");
      pill.className = "trail-pill";
      pill.textContent = item;
      hudTrail.appendChild(pill);
    });
  }

  function setAutoDemo(enabled) {
    autoDemo = enabled;
    autoDemoBtn.textContent = enabled ? "Auto-Demo: On" : "Auto-Demo: Off";
    autoDemoBtn.classList.toggle("active", enabled);

    if (demoTimer) {
      clearInterval(demoTimer);
      demoTimer = null;
    }

    if (enabled) {
      demoTimer = setInterval(() => {
        demoIndex = (demoIndex + 1) % demoSequence.length;
        const step = demoSequence[demoIndex];
        renderHUD(step.combo, step.label);
      }, 1700);
    }
  }

  autoDemoBtn.addEventListener("click", () => {
    setAutoDemo(!autoDemo);
  });

  presetButtons.forEach((btn) => {
    btn.addEventListener("click", () => {
      setAutoDemo(false);
      renderHUD(btn.dataset.combo, btn.dataset.label);
    });
  });

  function formatKeyEvent(e) {
    const mods = [];
    if (e.ctrlKey) mods.push("⌃");
    if (e.altKey) mods.push("⌥");
    if (e.shiftKey) mods.push("⇧");
    if (e.metaKey) mods.push("⌘");

    const rawKey = e.key;
    if (["Control", "Alt", "Shift", "Meta"].includes(rawKey)) {
      return mods.join("+");
    }

    let keyLabel = rawKey;
    if (rawKey === " ") keyLabel = "Space";
    else if (rawKey === "Enter") keyLabel = "↩";
    else if (rawKey === "Escape") keyLabel = "⎋";
    else if (rawKey === "Backspace") keyLabel = "⌫";
    else if (rawKey === "Tab") keyLabel = "⇥";
    else if (rawKey === "ArrowUp") keyLabel = "↑";
    else if (rawKey === "ArrowDown") keyLabel = "↓";
    else if (rawKey === "ArrowLeft") keyLabel = "←";
    else if (rawKey === "ArrowRight") keyLabel = "→";
    else if (rawKey.length === 1) keyLabel = rawKey.toUpperCase();

    return [...mods, keyLabel].join("+");
  }

  window.addEventListener("keydown", (e) => {
    if (e.repeat) return;
    const combo = formatKeyEvent(e);
    if (!combo) return;

    if (e.metaKey || e.ctrlKey || e.key === " ") {
      e.preventDefault();
    }

    setAutoDemo(false);
    renderHUD(combo, sampleBinds[combo] || null);
  });

  // Start auto-demo loop
  setAutoDemo(true);
})();
