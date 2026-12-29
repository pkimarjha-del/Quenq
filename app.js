(function () {
  "use strict";

  var panel = document.getElementById("panel");
  var panelToggle = document.getElementById("panel-toggle");
  var closePanel = document.getElementById("close-panel");
  var quenqFrame = document.getElementById("quenq");
  var inputToggle = document.getElementById("input-toggle");
  var inputStatus = document.getElementById("input-status");
  var storageStatus = document.getElementById("storage-status");
  var storageUsage = document.getElementById("storage-usage");
  var keyboardNavigation = false;

  quenqFrame.tabIndex = -1;

  function setPanelVisible(visible) {
    panel.hidden = !visible;
    panelToggle.setAttribute("aria-expanded", String(visible));
    if (visible) {
      closePanel.focus();
      refreshStorage();
    } else if (keyboardNavigation) {
      quenqFrame.focus();
    } else {
      panelToggle.focus();
    }
  }

  function formatBytes(bytes) {
    if (bytes < 1024) return bytes + " B";
    if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + " KiB";
    if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(1) + " MiB";
    return (bytes / (1024 * 1024 * 1024)).toFixed(2) + " GiB";
  }

  function refreshStorage() {
    if (!navigator.storage || typeof navigator.storage.estimate !== "function") {
      storageUsage.textContent = "Storage quota estimates are not available in this webOS browser.";
      return;
    }

    navigator.storage.estimate().then(function (estimate) {
      var usage = estimate.usage || 0;
      var quota = estimate.quota;
      storageUsage.textContent = quota
        ? "Wrapper origin usage: " + formatBytes(usage) + " of " + formatBytes(quota) + "."
        : "Wrapper origin usage: " + formatBytes(usage) + "; quota unavailable.";
    }).catch(function () {
      storageUsage.textContent = "Could not read the wrapper origin's storage estimate.";
    });
  }

  function requestPersistentStorage() {
    if (!navigator.storage || typeof navigator.storage.persist !== "function") {
      storageStatus.textContent = "Persistent storage is not supported by this webOS browser.";
      return;
    }

    navigator.storage.persist().then(function (persisted) {
      storageStatus.textContent = persisted
        ? "The wrapper origin was granted persistent storage."
        : "Persistent storage was not granted to the wrapper origin.";
      refreshStorage();
    }).catch(function () {
      storageStatus.textContent = "The browser could not grant persistent storage to the wrapper origin.";
    });
  }

  panelToggle.addEventListener("click", function () {
    setPanelVisible(panel.hidden);
  });
  closePanel.addEventListener("click", function () {
    setPanelVisible(false);
  });
  inputToggle.addEventListener("click", function () {
    keyboardNavigation = !keyboardNavigation;
    quenqFrame.tabIndex = keyboardNavigation ? 0 : -1;
    document.body.classList.toggle("keyboard-navigation", keyboardNavigation);
    inputToggle.setAttribute("aria-pressed", String(keyboardNavigation));
    inputStatus.textContent = keyboardNavigation
      ? "Keyboard navigation: on. Close this panel to focus Quenq; supported text fields can open the webOS keyboard."
      : "Keyboard navigation: off. The Magic Remote pointer and mouse remain available; use the panel button to turn keyboard navigation back on.";
  });
  document.getElementById("open-direct").addEventListener("click", function () {
    window.location.href = "https://quenq.com/";
  });

  document.addEventListener("keydown", function (event) {
    var remoteColorKey = event.keyCode === 403 || event.keyCode === 404;
    var shortcut = event.key === "F10" || (event.altKey && event.shiftKey && event.key.toLowerCase() === "q");
    if (remoteColorKey || shortcut) {
      event.preventDefault();
      setPanelVisible(panel.hidden);
    } else if (event.key === "Escape" && !panel.hidden) {
      setPanelVisible(false);
    }
  });

  requestPersistentStorage();
}());
