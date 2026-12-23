import { App } from "@capacitor/app";

function cerrarCapaAbierta() {
  const checkout = document.getElementById("checkout");
  if (checkout && getComputedStyle(checkout).display !== "none") {
    if (typeof window.cerrarCheckout === "function") window.cerrarCheckout();
    else checkout.style.display = "none";
    return true;
  }

  const modal = document.getElementById("modalProducto");
  if (modal && getComputedStyle(modal).display !== "none") {
    if (typeof window.cerrarProducto === "function") window.cerrarProducto();
    else modal.style.display = "none";
    return true;
  }

  const carrito = document.getElementById("carrito");
  if (carrito && carrito.classList.contains("abierto")) {
    if (typeof window.cerrarCarrito === "function") window.cerrarCarrito();
    else carrito.classList.remove("abierto");
    return true;
  }

  return false;
}

App.addListener("backButton", ({ canGoBack }) => {
  if (cerrarCapaAbierta()) return;

  if (canGoBack || window.history.length > 1) {
    window.history.back();
    return;
  }

  const pagina = window.location.pathname.split("/").pop().toLowerCase();
  if (pagina && pagina !== "index.html") {
    window.location.replace("./index.html");
    return;
  }

  App.exitApp();
});
