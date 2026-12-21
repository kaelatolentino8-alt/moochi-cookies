
/* ==========================================
   MOOCHI COOKIES — INTERACTIVE WEBSITE LAYER
   ========================================== */

(() => {
  const products = [
    {
      id: "classic",
      name: "Classic Chocolate Chip",
      category: "cookies",
      description: "Golden edges, gooey centres and generous chocolate chunks.",
      price: 85,
      tag: "BESTSELLER",
      image: "https://images.unsplash.com/photo-1499636136210-6f4ee915583e?auto=format&fit=crop&w=900&q=85"
    },
    {
      id: "double",
      name: "Double Chocolate",
      category: "cookies",
      description: "Rich cocoa cookie with extra chocolate pieces.",
      price: 95,
      tag: "CHOCOLATE LOVERS",
      image: "https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&w=900&q=85"
    },
    {
      id: "redvelvet",
      name: "Red Velvet",
      category: "cookies",
      description: "A soft red velvet cookie with a sweet creamy centre.",
      price: 95,
      tag: "CUSTOMER FAVOURITE",
      image: "https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=900&q=85"
    },
    {
      id: "tiramisu",
      name: "Tiramisu Cup",
      category: "cups",
      description: "Creamy layers inspired by the classic Italian dessert.",
      price: 125,
      tag: "A LITTLE INDULGENCE",
      image: "https://images.unsplash.com/photo-1486427944299-d1955d23e34d?auto=format&fit=crop&w=900&q=85"
    },
    {
      id: "strawberry",
      name: "Strawberry Cup",
      category: "cups",
      description: "Sweet strawberry layers and a soft cream filling.",
      price: 115,
      tag: "SWEET & CREAMY",
      image: "https://images.unsplash.com/photo-1578985545062-69928b1d9587?auto=format&fit=crop&w=900&q=85"
    },
    {
      id: "giftbox",
      name: "The Little Gift Box",
      category: "boxes",
      description: "A gift box filled with six assorted signature cookies.",
      price: 490,
      tag: "MADE FOR GIFTING",
      image: "https://images.unsplash.com/photo-1604413191066-4dd20bedf486?auto=format&fit=crop&w=900&q=85"
    }
  ];

  const money = amount =>
    new Intl.NumberFormat("cs-CZ", {
      style: "currency",
      currency: "CZK",
      maximumFractionDigits: 0
    }).format(amount);

  const escapeHTML = value =>
    String(value).replace(/[&<>"']/g, char => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;"
    })[char]);

  let activeCategory = "all";
  let cart = [];

  try {
    cart = JSON.parse(localStorage.getItem("moochi_cart")) || [];
    if (!Array.isArray(cart)) cart = [];
  } catch {
    cart = [];
  }

  /* BRAND AND PAGE */

  document.title = "MOOCHI — Cookies & Sweet Things";

  const logo = document.querySelector(".logo");
  if (logo) {
    logo.innerHTML = 'moochi<span>♡</span>';
    logo.setAttribute("aria-label", "Moochi Cookies home");
  }

  /* ADD INTERACTIVE STYLES */

  const style = document.createElement("style");

  style.textContent = `
    .moochi-filters {
      display:flex;
      flex-wrap:wrap;
      gap:10px;
      margin:0 0 30px;
    }

    .moochi-filter {
      border:1px solid #d9c4ae;
      background:#fffdf9;
      color:#70452f;
      padding:11px 20px;
      border-radius:30px;
      cursor:pointer;
      font:700 12px 'Nunito Sans',sans-serif;
      transition:.2s;
    }

    .moochi-filter:hover,
    .moochi-filter.active {
      background:#70452f;
      color:white;
      border-color:#70452f;
    }

    .moochi-card {
      background:#fffdf9;
      overflow:hidden;
    }

    .moochi-card-image {
      height:300px;
      position:relative;
      overflow:hidden;
      background:#eadfd1;
    }

    .moochi-card-image img {
      width:100%;
      height:100%;
      object-fit:cover;
      transition:transform .4s;
    }

    .moochi-card:hover img {
      transform:scale(1.05);
    }

    .moochi-tag {
      position:absolute;
      top:14px;
      left:14px;
      padding:8px 12px;
      background:#fffdf9;
      color:#70452f;
      font-size:9px;
      font-weight:800;
      letter-spacing:1px;
    }

    .moochi-card-info {
      padding:20px;
    }

    .moochi-card-info h3 {
      font-size:25px;
      margin:9px 0;
    }

    .moochi-card-info p {
      font-size:12px;
      color:#927d6e;
      line-height:1.7;
    }

    .moochi-card-bottom {
      display:flex;
      justify-content:space-between;
      align-items:center;
      gap:10px;
      margin-top:20px;
    }

    .moochi-price {
      color:#70452f;
      font-weight:800;
      font-size:16px;
    }

    .moochi-add {
      border:0;
      background:#70452f;
      color:white;
      padding:11px 15px;
      cursor:pointer;
      font:800 11px 'Nunito Sans',sans-serif;
    }

    .moochi-add:hover {
      background:#432b20;
    }

    .moochi-cart-panel {
      position:fixed;
      z-index:1001;
      top:0;
      right:0;
      width:min(430px,100%);
      height:100dvh;
      background:#fffdf9;
      padding:25px;
      transform:translateX(105%);
      transition:transform .3s;
      overflow-y:auto;
      box-shadow:-10px 0 40px #432b2020;
    }

    .moochi-cart-panel.open {
      transform:translateX(0);
    }

    .moochi-overlay {
      position:fixed;
      inset:0;
      z-index:1000;
      background:#25170f80;
      opacity:0;
      visibility:hidden;
      transition:.3s;
    }

    .moochi-overlay.open {
      opacity:1;
      visibility:visible;
    }

    .moochi-cart-header {
      display:flex;
      justify-content:space-between;
      align-items:center;
      border-bottom:1px solid #eadfd1;
      padding-bottom:18px;
    }

    .moochi-cart-header h2 {
      font-size:30px;
    }

    .moochi-close {
      border:0;
      background:none;
      font-size:27px;
      cursor:pointer;
      color:#70452f;
    }

    .moochi-cart-item {
      display:grid;
      grid-template-columns:65px 1fr;
      gap:13px;
      padding:18px 0;
      border-bottom:1px solid #eadfd1;
    }

    .moochi-cart-item img {
      width:65px;
      height:75px;
      object-fit:cover;
    }

    .moochi-cart-item h4 {
      color:#70452f;
      font-size:13px;
    }

    .moochi-cart-item p {
      font-size:12px;
      margin:5px 0;
    }

    .moochi-quantity {
      display:flex;
      align-items:center;
      gap:12px;
      margin-top:8px;
    }

    .moochi-quantity button {
      width:25px;
      height:25px;
      border:1px solid #d9c4ae;
      background:white;
      cursor:pointer;
    }

    .moochi-remove {
      border:0;
      background:none;
      color:#a66b5b;
      font-size:11px;
      cursor:pointer;
      margin-left:5px;
    }

    .moochi-cart-total {
      display:flex;
      justify-content:space-between;
      padding:22px 0;
      font-weight:800;
      font-size:17px;
    }

    .moochi-checkout {
      width:100%;
      padding:15px;
      background:#70452f;
      color:white;
      border:0;
      font-weight:800;
      cursor:pointer;
      font-family:inherit;
    }

    .moochi-empty {
      padding:45px 10px;
      text-align:center;
      color:#927d6e;
    }

    .moochi-toast {
      position:fixed;
      z-index:1100;
      bottom:25px;
      left:50%;
      transform:translate(-50%,20px);
      background:#70452f;
      color:white;
      padding:13px 22px;
      opacity:0;
      transition:.25s;
      pointer-events:none;
      font-size:12px;
    }

    .moochi-toast.show {
      opacity:1;
      transform:translate(-50%,0);
    }

    .moochi-custom-form {
      max-width:650px;
      margin:30px auto 0;
      text-align:left;
      display:grid;
      gap:15px;
    }

    .moochi-custom-form label {
      font-size:12px;
      font-weight:800;
      color:#70452f;
    }

    .moochi-custom-form input,
    .moochi-custom-form select,
    .moochi-custom-form textarea {
      width:100%;
      padding:13px;
      margin-top:7px;
      border:1px solid #d9c4ae;
      background:#fffdf9;
      font:14px 'Nunito Sans',sans-serif;
      color:#432b20;
    }

    .moochi-custom-form textarea {
      min-height:100px;
      resize:vertical;
    }

    .moochi-custom-form button {
      border:0;
      padding:15px;
      background:#70452f;
      color:white;
      font-weight:800;
      cursor:pointer;
    }

    .cart-link {
      cursor:pointer;
    }

    @media(max-width:700px) {
      .moochi-card-image {height:280px;}
      .moochi-cart-panel {padding:20px;}
    }
  `;

  document.head.appendChild(style);

  /* PRODUCT COLLECTION */

  const grid = document.querySelector(".product-grid");
  const shop = document.querySelector("#shop, .shop-section");

  if (!grid || !shop) return;

  const filters = document.createElement("div");
  filters.className = "moochi-filters";

  filters.innerHTML = `
    <button class="moochi-filter active" data-category="all">Everything</button>
    <button class="moochi-filter" data-category="cookies">🍪 Cookies</button>
    <button class="moochi-filter" data-category="cups">🍨 Dessert Cups</button>
    <button class="moochi-filter" data-category="boxes">🎁 Gift Boxes</button>
  `;

  grid.before(filters);

  function renderProducts() {
    const visible = products.filter(product =>
      activeCategory === "all" ||
      product.category === activeCategory
    );

    grid.innerHTML = visible.map(product => `
      <article class="moochi-card">
        <div class="moochi-card-image">
          <img src="${product.image}" alt="${escapeHTML(product.name)}" loading="lazy">
          <span class="moochi-tag">${product.tag}</span>
        </div>
        <div class="moochi-card-info">
          <p class="product-type">${product.category.toUpperCase()}</p>
          <h3>${escapeHTML(product.name)}</h3>
          <p>${escapeHTML(product.description)}</p>
          <div class="moochi-card-bottom">
            <span class="moochi-price">${money(product.price)}</span>
            <button class="moochi-add" data-add="${product.id}">
              ADD TO BAG +
            </button>
          </div>
        </div>
      </article>
    `).join("");

    filters.querySelectorAll("button").forEach(button => {
      button.classList.toggle(
        "active",
        button.dataset.category === activeCategory
      );
    });
  }

  filters.addEventListener("click", event => {
    const button = event.target.closest("[data-category]");
    if (!button) return;

    activeCategory = button.dataset.category;
    renderProducts();
  });

  /* CART STORAGE AND DISPLAY */

  function saveCart() {
    localStorage.setItem("moochi_cart", JSON.stringify(cart));
    renderCart();
  }

  function cartCount() {
    return cart.reduce((total, item) => total + item.quantity, 0);
  }

  function cartTotal() {
    return cart.reduce(
      (total, item) => total + item.price * item.quantity,
      0
    );
  }

  const overlay = document.createElement("div");
  overlay.className = "moochi-overlay";

  const panel = document.createElement("aside");
  panel.className = "moochi-cart-panel";
  panel.setAttribute("aria-label", "Shopping cart");
  panel.setAttribute("aria-modal", "true");
  panel.setAttribute("role", "dialog");

  panel.innerHTML = `
    <div class="moochi-cart-header">
      <h2>Your little bag ♡</h2>
      <button class="moochi-close" aria-label="Close cart">×</button>
    </div>
    <div class="moochi-cart-items"></div>
    <div class="moochi-cart-footer"></div>
  `;

  document.body.append(overlay, panel);

  const toast = document.createElement("div");
  toast.className = "moochi-toast";
  document.body.appendChild(toast);

  let toastTimer;

  function showToast(message) {
    toast.textContent = message;
    toast.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.remove("show"), 2200);
  }

  function openCart() {
    overlay.classList.add("open");
    panel.classList.add("open");
    panel.querySelector(".moochi-close").focus();
  }

  function closeCart() {
    overlay.classList.remove("open");
    panel.classList.remove("open");
  }

  function renderCart() {
    const count = cartCount();
    const cartLink = document.querySelector(".cart-link");

    if (cartLink) {
      cartLink.textContent = `Cart (${count})`;
      cartLink.setAttribute("aria-label", `Shopping cart, ${count} items`);
    }

    const items = panel.querySelector(".moochi-cart-items");
    const footer = panel.querySelector(".moochi-cart-footer");

    if (!cart.length) {
      items.innerHTML = `
        <div class="moochi-empty">
          <div style="font-size:45px">🍪</div>
          <h3>Your bag is waiting.</h3>
          <p>Let's fill it with something sweet.</p>
        </div>
      `;
      footer.innerHTML = "";
      return;
    }

    items.innerHTML = cart.map(item => `
      <div class="moochi-cart-item">
        <img src="${item.image}" alt="">
        <div>
          <h4>${escapeHTML(item.name)}</h4>
          <p>${money(item.price)} each</p>
          <div class="moochi-quantity">
            <button data-minus="${item.id}" aria-label="Decrease quantity">−</button>
            <span>${item.quantity}</span>
            <button data-plus="${item.id}" aria-label="Increase quantity">+</button>
            <button class="moochi-remove" data-remove="${item.id}">Remove</button>
          </div>
        </div>
      </div>
    `).join("");

    footer.innerHTML = `
      <div class="moochi-cart-total">
        <span>Subtotal</span>
        <span>${money(cartTotal())}</span>
      </div>
      <p style="font-size:11px;color:#927d6e;margin-bottom:15px">
        Delivery or pickup costs are not included.
      </p>
      <button class="moochi-checkout">CONTINUE TO ORDER ↗</button>
    `;
  }

  function addToCart(id) {
    const product = products.find(item => item.id === id);
    if (!product) return;

    const existing = cart.find(item => item.id === id);

    if (existing) {
      existing.quantity++;
    } else {
      cart.push({
        ...product,
        quantity: 1
      });
    }

    saveCart();
    showToast(`${product.name} added to your bag ♡`);
  }

  grid.addEventListener("click", event => {
    const button = event.target.closest("[data-add]");
    if (button) addToCart(button.dataset.add);
  });

  panel.addEventListener("click", event => {
    const minus = event.target.closest("[data-minus]");
    const plus = event.target.closest("[data-plus]");
    const remove = event.target.closest("[data-remove]");

    if (minus) {
      const item = cart.find(x => x.id === minus.dataset.minus);
      if (item) item.quantity--;
      cart = cart.filter(x => x.quantity > 0);
      saveCart();
    }

    if (plus) {
      const item = cart.find(x => x.id === plus.dataset.plus);
      if (item) item.quantity++;
      saveCart();
    }

    if (remove) {
      cart = cart.filter(x => x.id !== remove.dataset.remove);
      saveCart();
    }
  });

  panel.querySelector(".moochi-close").addEventListener("click", closeCart);
  overlay.addEventListener("click", closeCart);

  document.querySelector(".cart-link")?.addEventListener("click", event => {
    event.preventDefault();
    openCart();
  });

  document.addEventListener("keydown", event => {
    if (event.key === "Escape") closeCart();
  });

  /* ORDER REQUEST BY EMAIL */

  panel.addEventListener("click", event => {
    if (!event.target.closest(".moochi-checkout")) return;
    if (!cart.length) return;

    const summary = cart.map(item =>
      `${item.name} x ${item.quantity} = ${money(item.price * item.quantity)}`
    ).join("\n");

    const subject = encodeURIComponent("MOOCHI cookie order");
    const body = encodeURIComponent(
      `Hello Moochi!\n\nI'd like to order:\n\n${summary}\n\nSubtotal: ${money(cartTotal())}\n\nMy name:\nMy phone number:\nPickup or delivery:\nPreferred date:\n\nThank you!`
    );

    window.location.href =
      `mailto:hello@moochi.cz?subject=${subject}&body=${body}`;
  });

  /* CUSTOM COOKIE CAKE FORM */

  const custom = document.querySelector("#custom");

  if (custom) {
    custom.innerHTML = `
      <p class="eyebrow">MADE JUST FOR YOU</p>
      <h2>Your little celebration cake.</h2>
      <p>Design a personalized 4-inch cookie cake.
        Tell us what you have in mind and we'll get in touch.</p>

      <form class="moochi-custom-form">
        <label>
          Your name
          <input name="name" required placeholder="Your name">
        </label>

        <label>
          Email address
          <input name="email" type="email" required placeholder="you@example.com">
        </label>

        <label>
          Cookie cake flavour
          <select name="flavour">
            <option>Classic chocolate chip</option>
            <option>Double chocolate</option>
            <option>Red velvet</option>
          </select>
        </label>

        <label>
          Occasion
          <select name="occasion">
            <option>Birthday</option>
            <option>Anniversary</option>
            <option>Graduation</option>
            <option>Just because</option>
            <option>Other</option>
          </select>
        </label>

        <label>
          Your cake message
          <input name="message" maxlength="45" placeholder="Happy Birthday!">
        </label>

        <label>
          Preferred colours
          <input name="colours" placeholder="Cream, pink, brown...">
        </label>

        <label>
          Preferred date
          <input name="date" type="date">
        </label>

        <label>
          Extra details
          <textarea name="details" placeholder="Tell us about your dream cookie cake..."></textarea>
        </label>

        <button type="submit">SEND MY CUSTOM REQUEST ♡</button>
      </form>
    `;

    custom.querySelector("form").addEventListener("submit", event => {
      event.preventDefault();

      const data = new FormData(event.currentTarget);
      const lines = [...data.entries()].map(
        ([key, value]) => `${key}: ${value}`
      );

      const subject = encodeURIComponent("MOOCHI custom cookie cake request");
      const body = encodeURIComponent(
        "Hello Moochi!\n\nI'd like to request a personalized cookie cake.\n\n" +
        lines.join("\n")
      );

      window.location.href =
        `mailto:hello@moochi.cz?subject=${subject}&body=${body}`;
    });
  }

  /* INITIALIZE */

  renderProducts();
  renderCart();

  console.log("MOOCHI interactive layer loaded ♡");
})();
