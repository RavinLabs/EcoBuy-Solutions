(function () {
  "use strict";

  const config = window.ECOBUY_CONFIG || {};
  const apiBaseUrl = typeof config.apiBaseUrl === "string" ? config.apiBaseUrl.trim() : "";
  const productList = document.querySelector("#product-list");
  const catalogueStatus = document.querySelector("#catalogue-status");
  const cartSummary = document.querySelector("#cart-summary");
  const submitButton = document.querySelector("#submit-order");
  const orderStatus = document.querySelector("#order-status");
  const cart = new Map();
  const currency = new Intl.NumberFormat("en-IE", { style: "currency", currency: "EUR" });

  function apiUrl(path) {
    const base = apiBaseUrl.endsWith("/") ? apiBaseUrl : apiBaseUrl + "/";
    return new URL(path.replace(/^\//, ""), base);
  }

  function money(cents) {
    return currency.format(cents / 100);
  }

  function updateCartSummary() {
    const count = Array.from(cart.values()).reduce((sum, quantity) => sum + quantity, 0);
    cartSummary.textContent = count === 0
      ? "No items selected."
      : count + (count === 1 ? " item selected." : " items selected.") + " Quantities are limited to five per product.";
    submitButton.disabled = count === 0;
  }

  function createProductCard(product) {
    const card = document.createElement("article");
    card.className = "product-card";

    const visual = document.createElement("div");
    visual.className = "product-visual";
    visual.setAttribute("aria-hidden", "true");
    visual.textContent = product.name.slice(0, 1).toUpperCase();

    const category = document.createElement("p");
    category.className = "product-category";
    category.textContent = product.category;

    const title = document.createElement("h3");
    title.textContent = product.name;

    const description = document.createElement("p");
    description.className = "product-description";
    description.textContent = product.description;

    const footer = document.createElement("div");
    footer.className = "product-footer";

    const price = document.createElement("strong");
    price.className = "product-price";
    price.textContent = money(product.priceCents);

    const addButton = document.createElement("button");
    addButton.className = "add-button";
    addButton.type = "button";
    addButton.textContent = "Add";
    addButton.setAttribute("aria-label", "Add " + product.name + " to mock order");
    addButton.addEventListener("click", function () {
      const current = cart.get(product.productId) || 0;
      if (current >= 5) {
        orderStatus.textContent = "The demo limit is five units per product.";
        return;
      }
      cart.set(product.productId, current + 1);
      orderStatus.textContent = "";
      updateCartSummary();
    });

    footer.append(price, addButton);
    card.append(visual, category, title, description, footer);
    return card;
  }

  async function loadProducts() {
    if (!apiBaseUrl || apiBaseUrl.includes("replace-with-your-api-id")) {
      catalogueStatus.textContent = "Set the API URL in the local config.js file to load the demo catalogue.";
      return;
    }

    try {
      const response = await fetch(apiUrl("products"), { headers: { Accept: "application/json" } });
      if (!response.ok) {
        throw new Error("Catalogue request failed with status " + response.status);
      }
      const payload = await response.json();
      if (!payload || !Array.isArray(payload.products)) {
        throw new Error("Catalogue response did not contain a products list.");
      }
      productList.replaceChildren();
      payload.products.forEach(function (product) {
        if (
          typeof product.productId === "string" &&
          typeof product.name === "string" &&
          typeof product.category === "string" &&
          typeof product.description === "string" &&
          Number.isSafeInteger(product.priceCents) &&
          product.priceCents >= 0
        ) {
          productList.append(createProductCard(product));
        }
      });
      catalogueStatus.textContent = productList.childElementCount
        ? productList.childElementCount + " synthetic products loaded."
        : "The catalogue is empty. Check the synthetic seed records.";
    } catch (error) {
      catalogueStatus.textContent = "The demo catalogue could not be loaded. Check the API URL, CORS settings, and deployment.";
      console.error("EcoBuy catalogue request failed:", error.message);
    }
  }

  async function submitMockOrder() {
    if (!apiBaseUrl || cart.size === 0) {
      return;
    }
    submitButton.disabled = true;
    orderStatus.textContent = "Submitting a mock order…";
    const items = Array.from(cart, function (entry) {
      return { productId: entry[0], quantity: entry[1] };
    });

    try {
      const response = await fetch(apiUrl("demo-orders"), {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({ items: items })
      });
      const payload = await response.json().catch(function () { return {}; });
      if (!response.ok) {
        throw new Error(payload.message || "Mock-order request failed with status " + response.status);
      }
      orderStatus.textContent = "Mock order created: " + payload.orderId + ". No payment was taken.";
      cart.clear();
      updateCartSummary();
    } catch (error) {
      orderStatus.textContent = "The mock order could not be created. Check the API deployment and try again.";
      console.error("EcoBuy mock-order request failed:", error.message);
      updateCartSummary();
    }
  }

  submitButton.addEventListener("click", submitMockOrder);
  updateCartSummary();
  loadProducts();
}());
