'use strict';
const $ = (s) => document.querySelector(s),
  esc = (x) =>
    String(x ?? '').replace(
      /[&<>"']/g,
      (c) =>
        ({
          '&': '&amp;',
          '<': '&lt;',
          '>': '&gt;',
          '"': '&quot;',
          "'": '&#39;',
        })[c],
    );
const read = (k, d) => {
    try {
      return JSON.parse(localStorage.getItem('hooeats.' + k)) ?? d;
    } catch {
      return d;
    }
  },
  save = (k, v) => localStorage.setItem('hooeats.' + k, JSON.stringify(v));
let eateries = [],
    accounts = read('accounts', []),
    reviews = [],
    user = sessionStorage.getItem('hooeats.user') || '';
const app = $('#app'),
  modal = $('#modal');
const current = () => accounts.find((a) => a.username === user),
  byId = (id) => eateries.find((e) => e.eatery_ID === Number(id)),
  rv = (id) => reviews.filter((r) => r.eatery_ID === id),
  avg = (id) => {
    const a = rv(id);
    return a.length ? a.reduce((s, r) => s + r.rating, 0) / a.length : null;
  },
  rating = (id) =>
    avg(id) === null
      ? 'Not yet rated'
      : `★ ${avg(id).toFixed(1)} · ${rv(id).length} ${rv(id).length === 1 ? 'review' : 'reviews'}`,
  money = (n) => '$'.repeat(n),
  options = (a, v) =>
    a
      .map((x) => `<option ${x === v ? 'selected' : ''}>${esc(x)}</option>`)
      .join('');
function toast(s) {
  $('#toast').textContent = s;
  $('#toast').style.display = 'block';
  setTimeout(() => ($('#toast').style.display = 'none'), 2600);
}
function card(e, rank) {
  return `<a class="card" href="#restaurant/${e.eatery_ID}">
    ${rank ? `<span class="rank" aria-label="Rank ${rank}">${rank}</span>` : ''}
    <div class="card-info">
      <h3>${esc(e.name)}</h3>
      <p class="muted">${esc(e.street_address)}${e.phone ? ` · ${esc(e.phone)}` : ''}</p>
      ${rank ? '' : `<p class="muted">${esc(e.hours_of_operation)}${e.ways.length ? ` · ${esc(e.ways.join(', '))}` : ''}</p>`}
    </div>
    <div class="card-meta">
      <p class="stars">${rating(e.eatery_ID)}</p>
      <p class="muted">${esc(e.type_of_cuisine)} · ${money(e.price_level)} · ${e.distance_from_rotunda} mi</p>
    </div>
  </a>`;
}

function home() {
  const top = eateries
    .filter((e) => avg(e.eatery_ID) !== null)
    .sort(
      (a, b) =>
        avg(b.eatery_ID) - avg(a.eatery_ID) ||
        rv(b.eatery_ID).length - rv(a.eatery_ID).length,
    )
    .slice(0, 3);

  explore(`<section class="landing" aria-labelledby="home-title">
    <h1 id="home-title">Where Hoos eat<span>.</span></h1>
    <p>Find restaurants near UVA and see what students recommend.</p>
  </section>`, top);
}

function explore(intro = '', top = []) {
  const heading = intro ? 'h2' : 'h1';
  app.innerHTML = `${intro}
    <section class="directory ${intro ? 'section' : ''}" aria-labelledby="directory-title">
      <${heading} id="directory-title">${intro ? 'Browse eateries' : 'Explore eateries'}</${heading}>
      <form id="directory-controls">
        <div class="toolbar">
          <input id="search" type="search" placeholder="Search by name, cuisine, or address" aria-label="Search eateries">
          <select id="sort" aria-label="Sort eateries">
            <option value="rating">Highest rating</option>
            <option value="ratingAsc">Lowest rating</option>
            <option value="distance">Nearest</option>
            <option value="distanceDesc">Farthest</option>
            <option value="price">Lowest price</option>
            <option value="priceDesc">Highest price</option>
            <option value="name">Name A–Z</option>
          </select>
        </div>
        <details>
          <summary>Filters</summary>
          <div class="filters">
            <label>Cuisine
              <select id="cuisine"><option>All</option>${options([...new Set(eateries.map((e) => e.type_of_cuisine))].sort())}</select>
            </label>
            <label>Maximum price
              <select id="price"><option value="4">Any</option><option value="1">$</option><option value="2">$$</option><option value="3">$$$</option></select>
            </label>
            <label>Maximum distance (mi)
              <input id="distance" type="number" min="0" step="0.1" placeholder="Any">
            </label>
            <label>Minimum rating
              <select id="minrating"><option value="0">Any</option>${options([1, 2, 3, 4, 5])}</select>
            </label>
            <label>Ordering
              <select id="way"><option>Any</option>${options(['Dine-in', 'Pickup', 'Delivery'])}</select>
            </label>
          </div>
          <button class="outline spaced" type="reset">Reset filters and search</button>
        </details>
      </form>
      <p id="count" class="muted" role="status"></p>
      <div id="results" class="eatery-list"></div>
      <div id="pagination" class="row spaced"></div>
    </section>
    ${top.length ? `<section class="section" aria-labelledby="leaderboard-title">
      <h2 id="leaderboard-title">Top rated</h2>
      <div class="eatery-list">${top.map((eatery, index) => card(eatery, index + 1)).join('')}</div>
    </section>` : ''}`;

  let currentPage = 1;
  const pageSize = 20;
  
  function update() {
    let q = $('#search').value.toLowerCase(),
      c = $('#cuisine').value,
      p = +$('#price').value,
      d = $('#distance').value,
      m = +$('#minrating').value,
      w = $('#way').value,
      s = $('#sort').value;
    let a = eateries.filter(
      (e) =>
        [
          e.name,
          e.type_of_cuisine,
          e.street_address,
          e.hours_of_operation,
          e.phone,
          ...e.ways,
        ]
          .join(' ')
          .toLowerCase()
          .includes(q) &&
        (c === 'All' || e.type_of_cuisine === c) &&
        e.price_level <= p &&
        (!d || e.distance_from_rotunda <= +d) &&
        (!m || (avg(e.eatery_ID) ?? 0) >= m) &&
        (w === 'Any' || e.ways.includes(w)),
    );
    const compare = {
      rating: (a, b) => (avg(b.eatery_ID) ?? -1) - (avg(a.eatery_ID) ?? -1),
      ratingAsc: (a, b) => (avg(a.eatery_ID) ?? 6) - (avg(b.eatery_ID) ?? 6),
      distance: (a, b) => a.distance_from_rotunda - b.distance_from_rotunda,
      distanceDesc: (a, b) => b.distance_from_rotunda - a.distance_from_rotunda,
      price: (a, b) => a.price_level - b.price_level,
      priceDesc: (a, b) => b.price_level - a.price_level,
      name: (a, b) => a.name.localeCompare(b.name),
    };
    
a.sort(compare[s]);

const totalPages = Math.max(1, Math.ceil(a.length / pageSize));

currentPage = Math.min(currentPage, totalPages);

const start = (currentPage - 1) * pageSize;
const end = start + pageSize;

const pageEateries = a.slice(start, end);

$('#count').textContent = a.length
  ? `Showing ${start + 1}–${Math.min(end, a.length)} of ${a.length} eateries`
  : '0 eateries';

$('#results').innerHTML = pageEateries.length
  ? pageEateries.map((eatery) => card(eatery)).join('')
  : '<p class="empty">No matching eateries.</p>';

$('#pagination').innerHTML = totalPages > 1 ? `
  <button type="button" id="prevPage"
    ${currentPage === 1 ? 'disabled' : ''}>
    Previous
  </button>

  <span>Page ${currentPage} of ${totalPages}</span>

  <button type="button" id="nextPage"
    ${currentPage === totalPages ? 'disabled' : ''}>
    Next
  </button>
` : '';

if (totalPages > 1) {
  $('#prevPage').onclick = () => {
    currentPage--;
    update();
  };

  $('#nextPage').onclick = () => {
    currentPage++;
    update();
  };
}

  }
  const controls = $('#directory-controls');
  controls.addEventListener('input', () => {
  currentPage = 1;
  update();
  });
  controls.addEventListener('submit', (event) => event.preventDefault());
  controls.addEventListener('reset', () => {
  currentPage = 1;
  queueMicrotask(update);
  });
  update();
}
function reviewMarkup(r) {
  return `<article class="review"><div class="row"><strong>${esc(r.anonymity ? 'Anonymous' : r.reviewer)}</strong><span class="stars">${'★'.repeat(r.rating)}${'☆'.repeat(5 - r.rating)}</span><span class="muted">${esc(r.date)}</span></div><p>${esc(r.comments)}</p>${r.items?.length ? `<p class="muted">Recommended: ${r.items.map(esc).join(', ')}</p>` : ''}</article>`;
}
function restaurant(id) {
  let e = byId(id);
  if (!e) {
    app.innerHTML =
      '<p>Restaurant not found. <a href="#explore">Return to explore.</a></p>';
    return;
  }
  let mine = rv(e.eatery_ID).find((r) => r.reviewer === user),
    recommendations = {};
  rv(e.eatery_ID).forEach((r) =>
    (r.items || []).forEach(
      (x) => (recommendations[x] = (recommendations[x] || 0) + 1),
    ),
  );
  app.innerHTML = `<a class="muted" href="#explore">All eateries</a><section class="section hero"><div class="eyebrow">${esc(e.type_of_cuisine)}</div><h1>${esc(e.name)}</h1><p class="stars">${rating(e.eatery_ID)}</p><p>${money(e.price_level)} · ${e.distance_from_rotunda} miles from the Rotunda</p></section><div class="section detail"><section><div class="panel"><h3>Top recommended dishes</h3>${
    Object.entries(recommendations)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 3)
      .map(
        ([x, n]) =>
          `<div class="menu-row">${esc(x)} <span>${n} recommendations</span></div>`,
      )
      .join('') || '<p class="muted">No recommendations yet.</p>'
  }</div><div class="panel section"><h3>My review</h3>${mine ? reviewMarkup({ ...mine, anonymity: false }) : '<p class="muted">Share your experience.</p>'}<button id="write">${mine ? 'Edit my review' : 'Write a review'}</button>${mine ? '<button id="delete" class="danger">Delete</button>' : ''}</div><div class="panel section"><h3>Student reviews</h3><div class="toolbar"><input id="reviewSearch" placeholder="Search reviews"><select id="reviewSort"><option value="new">Newest</option><option value="old">Oldest</option><option value="high">Highest rated</option><option value="low">Lowest rated</option></select></div><div class="row"><label>Rating <select id="reviewRating"><option value="0">Any</option>${[1, 2, 3, 4, 5].map((n) => `<option>${n}</option>`)}</select></label><label>Since <input id="reviewDate" type="date"></label></div><div id="reviewList"></div></div></section><aside class="panel"><h3>Restaurant information</h3><p>${esc(e.street_address)}, Charlottesville</p><p>Hours: ${esc(e.hours_of_operation)}</p><p>Phone: ${esc(e.phone || 'Unavailable')}</p><div class="tags">${e.ways.map((w) => `<span class="tag">${esc(w)}</span>`).join('')}</div><h3>Menu</h3>${e.menu.map((m) => `<div class="menu-row"><span>${esc(m.name)}${m.best ? ' ★' : ''}</span><span>$${Number(m.price).toFixed(2)}</span></div>`).join('') || '<p class="muted">Menu unavailable in demo data.</p>'}</aside></div>`;
  $('#write').onclick = () => (current() ? reviewForm(e, mine) : auth());
  if (mine)
    $('#delete').onclick = () => {
      if (confirm('Delete your review?')) {
        reviews = reviews.filter((r) => r !== mine);
        save('reviews', reviews);
        render();
        toast('Review deleted');
      }
    };
  function update() {
    let q = $('#reviewSearch').value.toLowerCase(),
      s = $('#reviewSort').value,
      ra = +$('#reviewRating').value,
      d = $('#reviewDate').value;
    let list = rv(e.eatery_ID).filter(
      (r) =>
        [
          r.anonymity ? 'Anonymous' : r.reviewer,
          r.comments,
          r.rating,
          ...(r.items || []),
        ]
          .join(' ')
          .toLowerCase()
          .includes(q) &&
        (!ra || r.rating === ra) &&
        (!d || r.date >= d),
    );
    list.sort((a, b) =>
      s === 'high'
        ? b.rating - a.rating
        : s === 'low'
          ? a.rating - b.rating
          : s === 'old'
            ? a.date.localeCompare(b.date)
            : b.date.localeCompare(a.date),
    );
    $('#reviewList').innerHTML =
      list.map(reviewMarkup).join('') ||
      '<p class="empty">No matching reviews.</p>';
  }
  ['reviewSearch', 'reviewSort', 'reviewRating', 'reviewDate'].forEach(
    (x) => ($('#' + x).oninput = update),
  );
  update();
}
function openModal(html) {
  $('#modal-body').innerHTML = html;
  if (!modal.open) modal.showModal();
}
function reviewForm(e, mine) {
  openModal(
    `<h2>${mine ? 'Edit' : 'Write'} review</h2>
    <p>${esc(e.name)}</p>
    <form id="reviewForm">
    <label>Rating<select name="rating" required>${options(['1', '2', '3', '4', '5'], String(mine?.rating || 5))}</select></label>
    <label>Comments<textarea name="comments" maxlength="1500">
    ${esc(mine?.comments || '')}</textarea></label>
    <label>Recommended items (menu selections)</label>
    ${e.menu.map((m) => `<label><input type="checkbox" name="item" value="${esc(m.name)}" 
    ${mine?.items?.includes(m.name) ? 'checked' : ''}> 
    ${esc(m.name)}</label>`).join('') || '<p class="muted">No menu items available.</p>'}
    <label><input type="checkbox" name="anonymous" 
    ${mine?.anonymity ? 'checked' : ''}> 
    Post anonymously</label>
    <p class="error" id="reviewError"></p>
    <button class="full spaced">Save review</button>
    </form>`,
  );
  $('#reviewForm').onsubmit = async (ev) => {
    ev.preventDefault();
    if (!current()) return;
    let f = new FormData(ev.target)

    try {
      const response = await fetch('./API/reviews.php', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
          eatery_ID: e.eatery_ID,
          rating: +f.get('rating'),
          comments: f.get('comments'),
          anonymity: f.has('anonymous'),
          items: f.getAll('item')
    })
  });

  const data = await response.json();
  if (!response.ok || !data.success) {
      $('#reviewError').textContent =
      data.error || 'Review could not be saved.';;
      return;
  }
      
  //update reviews list display w/ new review
  const reviewResponse = await fetch('./API/reviews.php', {cache: 'no-store'});
  if (!reviewResponse.ok) {
      $('#reviewError').textContent =
      'Could not load reviews.';;
      return;
  }

  reviews = await reviewResponse.json();
      
    modal.close();
    render();
    toast('Review saved');
  }
  catch (error) {
    console.error(error);

    $('#reviewError').textContent =
      'Unable to complete the review request.';
  }
};
}
function auth(register = false, owner = false) {
  openModal(
    `<h2>${register ? 'Create account' : 'Sign in'}</h2>
    ${register ? 
    '<p class="muted">Create an account by filling out the following information.</p>' 
    :
    '<p class="muted">Sign in using your username and password.</p>'}
    <form id="authForm">
    <label>username<input name="username" required maxlength="50" pattern="[A-Za-z0-9_]+" placeholder="username"></label>
    <label>password<input name="password" type="password" required placeholder="password"></label>
    ${register ? 
      `<label>first name<input name="first_name" required placeholder="first name"></label>
      <label>middle name<input name="middle_name" placeholder="middle name (optional)"></label>
      <label>last name<input name="last_name" required placeholder="last name"></label>
      <label>display name<input name="displayname" required placeholder="display name"></label>
      <div class="button-row">
      <button type="button" class="${owner ? 'outline' : ''}" id="toggleCustomer">
      Customer
      </button>
      <button type="button" class="${owner ? '' : 'outline'}" id="toggleOwner">
      Owner
      </button>
      </div>
      ${owner ? 
        '<label>business email<input name="email" type="email" required placeholder="email"></label>'
        : 
        `<label>UVA email<input name="email" type="email" required placeholder="email@virginia.edu"></label>
        <label>computing id<input name="computing_id" required placeholder="computing id"></label>`
      }`
      : 
      ''}
    <p class="error" id="authError"></p>
    <button class="full spaced">${register ? 'Create account' : 'Sign in'}</button>
    </form>
    <button class="outline full spaced" id="toggleAuth"> 
    
    ${register ? 'Already registered? Sign in' : 'Create account'}
    </button>`);
  $('#toggleAuth').onclick = () => auth(!register, owner);
  if (register) {
    $('#toggleCustomer').onclick = () => auth(register, false);
    $('#toggleOwner').onclick = () => auth(register, true);
  };
  $('#authForm').onsubmit = async (ev) => {
    ev.preventDefault();
    
    let f = new FormData(ev.target);

    try {

    // response variable
    let response;
      
    // registering
    if (register) {

      // registering as owner
      if (owner) {
      $('#authError').textContent =
        'to implement';
      return;
      }

      // registering as customer
      else if (!owner) {
      // get account info from form and send to register.php
      response = await fetch('./API/register.php', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          username: f.get('username').toLowerCase(),
          password: f.get('password'),
          first_name: f.get('first_name'),
          last_name: f.get('last_name'),
          displayname: f.get('displayname'),
          email: f.get('email')
        })
      });
    }
  }
      
  // else fetch data from form to send to login.php
  else {
    response = await fetch('./API/login.php', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
    username: f.get('username'),
    password: f.get('password')
    })
    });
  }
      
  const data = await response.json();
  // return message if registration failed
  if (!response.ok || !data.success) {
    $('#authError').textContent =
      data.error || 'Registration failed.';
      return;
  }

  // update user info
  accounts = accounts.filter(
    (a) => a.username !== data.user.username
  );
  accounts.push(data.user);
  user = data.user.username;

  modal.close();
  render();
  toast(register ? 
      'Account created successfully'
      : 'Signed in successfully');
  }
catch (error) {
    console.error(error);

    $('#authError').textContent =
      'Unable to complete the sign in/create account request.';
}
}
};
function profile() {
  let a = current();
  if (!a) {
    app.innerHTML =
      '<div class="panel"><h2>My reviews</h2><p>Sign in to view your reviews.</p><button id="signin">Sign in</button></div>';
    $('#signin').onclick = () => auth();
    return;
  }
  app.innerHTML = `<h2>My profile</h2><div class="detail"><section class="panel"><h3>${esc(a.displayname)}</h3><p>${esc(a.email)}</p><form id="profileForm"><label>Display name<input name="displayname" value="${esc(a.displayname)}" required></label><label>Demo phone<input name="phone" value="${esc(a.phone)}" type="tel"></label><button class="spaced">Save profile</button></form><button id="logout" class="outline spaced">Sign out</button></section><section class="panel"><h3>My reviews</h3>${
    reviews
      .filter((r) => r.reviewer === user)
      .map(
        (r) =>
          `<a href="#restaurant/${r.eatery_ID}"><strong>${esc(byId(r.eatery_ID)?.name)}</strong>${reviewMarkup({ ...r, anonymity: false })}</a>`,
      )
      .join('') || '<p class="muted">No reviews yet.</p>'
  }</section></div>`;
  $('#profileForm').onsubmit = (ev) => {
    ev.preventDefault();
    let f = new FormData(ev.target);
    a.displayname = f.get('displayname');
    a.phone = f.get('phone');
    save('accounts', accounts);
    render();
    toast('Profile saved');
  };
  $('#logout').onclick = logout;
}
function logout() {
  user = '';
  sessionStorage.removeItem('hooeats.user');
  location.hash = 'home';
  render();
  toast('Signed out');
}
function owner() {
  let a = current();
  if (!a) {
    app.innerHTML =
      '<div class="panel"><h2>Manage eateries</h2><p>Sign in to access the demo owner tools.</p><button id="signin">Sign in</button></div>';
    $('#signin').onclick = () => auth();
    return;
  }
  let managed = eateries.filter((e) => a.managed.includes(e.eatery_ID));
  app.innerHTML = `<h2>Owner dashboard</h2><div class="notice">You can manage the demo restaurants you add.</div><div class="panel"><h3>Your managed restaurants</h3>${managed.map((e) => `<div class="menu-row"><a href="#restaurant/${e.eatery_ID}">${esc(e.name)}</a><button data-edit="${e.eatery_ID}">Edit / menu</button></div>`).join('') || '<p class="muted">No assigned restaurants.</p>'}<button class="spaced" id="newEatery">Add demo restaurant</button></div>`;
  $('#newEatery').onclick = () => ownerForm();
  document
    .querySelectorAll('[data-edit]')
    .forEach((b) => (b.onclick = () => ownerForm(byId(b.dataset.edit))));
}
function ownerForm(e) {
  let a = current();
  if (!a || (e && !a.managed.includes(e.eatery_ID))) return;
  openModal(
    `<h2>${e ? 'Edit' : 'Add demo'} eatery</h2><form id="ownerForm"><label>Name<input name="name" required value="${esc(e?.name || '')}"></label><label>Cuisine<input name="cuisine" required value="${esc(e?.type_of_cuisine || '')}"></label><label>Address<input name="address" required value="${esc(e?.street_address || '')}"></label><label>Hours<input name="hours" required value="${esc(e?.hours_of_operation || '')}"></label><label>Price tier<select name="price">${options(['1', '2', '3', '4'], String(e?.price_level || 2))}</select></label><label>Distance (mi)<input name="distance" type="number" min="0" step=".01" required value="${e?.distance_from_rotunda || 0}"></label>${['Dine-in', 'Pickup', 'Delivery'].map((w) => `<label><input type="checkbox" name="ways" value="${w}" ${e?.ways.includes(w) ? 'checked' : ''}> ${w}</label>`).join('')}<label>Menu (one per line: name | price | best seller yes/no)<textarea name="menu">${esc(e?.menu.map((m) => `${m.name} | ${m.price} | ${m.best ? 'yes' : 'no'}`).join('\n') || '')}</textarea></label><p class="error" id="ownerError"></p><button class="full spaced">Save eatery</button></form>`,
  );
  $('#ownerForm').onsubmit = (ev) => {
    ev.preventDefault();
    let f = new FormData(ev.target),
      menu = [];
    for (let line of String(f.get('menu'))
      .split('\n')
      .filter((x) => x.trim())) {
      let [name, price, best] = line.split('|').map((x) => x.trim());
      if (!name || !price || !Number.isFinite(+price) || +price < 0) {
        $('#ownerError').textContent =
          'Use name | price | yes/no for every menu item.';
        return;
      }
      menu.push({ name, price: +price, best: best === 'yes' });
    }
    let id =
      e?.eatery_ID ?? Math.max(0, ...eateries.map((x) => x.eatery_ID)) + 1;
    let obj = {
      eatery_ID: id,
      name: f.get('name'),
      type_of_cuisine: f.get('cuisine'),
      street_address: f.get('address'),
      phone: e?.phone || '',
      hours_of_operation: f.get('hours'),
      price_level: +f.get('price'),
      distance_from_rotunda: +f.get('distance'),
      ways: f.getAll('ways'),
      menu,
    };
    if (e) eateries = eateries.map((x) => (x.eatery_ID === id ? obj : x));
    else {
      eateries.push(obj);
      a.managed.push(id);
      save('accounts', accounts);
    }
    save('eateries', eateries);
    modal.close();
    render();
    toast('Restaurant saved');
  };
}

function render() {
  let [page, id] = (location.hash.slice(1) || 'home').split('/');
  document.querySelectorAll('nav a').forEach((link) => {
    if (link.hash === `#${page === 'restaurant' ? 'explore' : page}`) {
      link.setAttribute('aria-current', 'page');
    } else {
      link.removeAttribute('aria-current');
    }
  });
  $('#account').textContent = current() ? current().displayname : 'Sign in';
  $('#account').onclick = () =>
    current() ? (location.hash = 'profile') : auth();
  (
    ({ home, explore, profile, owner, restaurant: () => restaurant(id) })[
      page
    ] || home
  )();
}
$('.close').onclick = () => modal.close();
window.addEventListener('hashchange', () => {
  render();
  window.scrollTo(0, 0);
});


async function initialize() {
  try {
    const [eateryResponse, reviewResponse] = await Promise.all([
      fetch('./API/eateries.php'),
      fetch('./API/reviews.php')
    ]);

    if (!eateryResponse.ok || !reviewResponse.ok) {
      throw new Error('Failed to load data');
    }

    eateries = await eateryResponse.json();
    reviews = await reviewResponse.json();

    render();

    console.log(`Loaded ${eateries.length} restaurants`);
    console.log(`Loaded ${reviews.length} reviews`);

  } catch (error) {
    console.error(error);
    app.textContent = 'Unable to load data.';
  }
}

initialize();

