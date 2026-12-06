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
    leaderboard = [],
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
    if (a.length) return a.reduce((s, r) => s + r.rating, 0) / a.length;
    const e = byId(id);
    return e && e.avg_rating !== null && e.avg_rating !== undefined ? e.avg_rating : null;
  },
  rating = (id, eateryObj = null) => {
    const a = eateryObj && eateryObj.avg_rating !== undefined ? eateryObj.avg_rating : avg(id);
    const cnt = eateryObj && eateryObj.review_count !== undefined ? eateryObj.review_count : rv(id).length;
    return a === null
      ? 'Not yet rated'
      : `★ ${Number(a).toFixed(1)} · ${cnt} ${cnt === 1 ? 'review' : 'reviews'}`;
  },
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
      <p class="stars">${rating(e.eatery_ID, e)}</p>
      <p class="muted">${esc(e.type_of_cuisine)} · ${money(e.price_level)} · ${e.distance_from_rotunda} mi</p>
    </div>
  </a>`;
}

function home() {
  explore(`<section class="landing" aria-labelledby="home-title">
    <h1 id="home-title">Where Hoos eat<span>.</span></h1>
    <p>Find restaurants near UVA and see what students recommend.</p>
  </section>`, leaderboard);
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
  let filtered = eateries.slice();
  let reqCounter = 0;
  let timer = null;

  function drawPage() {
    const totalPages = Math.max(1, Math.ceil(filtered.length / pageSize));
    currentPage = Math.min(currentPage, totalPages);
    const start = (currentPage - 1) * pageSize;
    const end = start + pageSize;
    const pageEateries = filtered.slice(start, end);

    $('#count').textContent = filtered.length
      ? `Showing ${start + 1}–${Math.min(end, filtered.length)} of ${filtered.length} eateries`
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
        drawPage();
      };
      $('#nextPage').onclick = () => {
        currentPage++;
        drawPage();
      };
    }
  }

  async function update() {
    const id = ++reqCounter;
    const params = new URLSearchParams({
      search: $('#search').value.trim(),
      cuisine: $('#cuisine').value,
      price: $('#price').value,
      distance: $('#distance').value,
      minrating: $('#minrating').value,
      way: $('#way').value,
      sort: $('#sort').value,
    });

    try {
      const res = await fetch(`./API/eateries.php?${params.toString()}`);
      if (!res.ok) throw new Error('Filter query failed');
      const rows = await res.json();
      if (id !== reqCounter) return;
      filtered = rows;
      drawPage();
    } catch (err) {
      console.error(err);
    }
  }

  const controls = $('#directory-controls');
  controls.addEventListener('input', (ev) => {
    currentPage = 1;
    clearTimeout(timer);
    const delay = ev.target.tagName === 'INPUT' ? 180 : 0;
    timer = setTimeout(update, delay);
  });
  controls.addEventListener('submit', (event) => event.preventDefault());
  controls.addEventListener('reset', () => {
    currentPage = 1;
    queueMicrotask(update);
  });
  drawPage();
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
  const isOwner = current()?.is_owner || false;
  rv(e.eatery_ID).forEach((r) =>
    (r.items || []).forEach(
      (x) => (recommendations[x] = (recommendations[x] || 0) + 1),
    ),
  );
  app.innerHTML = `<a class="muted" href="#explore">All eateries</a><section class="section hero"><div class="eyebrow">${esc(e.type_of_cuisine)}</div><h1>${esc(e.name)}</h1><p class="stars">${rating(e.eatery_ID, e)}</p><p>${money(e.price_level)} · ${e.distance_from_rotunda} miles from the Rotunda</p></section><div class="section detail"><section><div class="panel"><h3>Top recommended dishes</h3>${
    Object.entries(recommendations)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 3)
      .map(
        ([x, n]) =>
          `<div class="menu-row">${esc(x)} <span>${n} recommendations</span></div>`,
      )
      .join('') || '<p class="muted">No recommendations yet.</p>'
    }</div>

  <div class="panel section">
    <h3>My review</h3>
    ${mine ? reviewMarkup({ ...mine, anonymity: false }) : ''}
    ${isOwner
      ? '<p class="muted">Only customer accounts can write reviews.</p>'
      : `
        ${mine ? '' : '<p class="muted">Share your experience.</p>'}
        <button id="write">
          ${mine ? 'Edit my review' : 'Write a review'}
        </button>
      `
    }
    ${mine ? '<button id="delete" class="danger">Delete</button>' : ''}
  </div>
  <div class="panel section">
    <h3>Student reviews</h3>

    <div class="toolbar">
      <input id="reviewSearch" placeholder="Search reviews">

      <select id="reviewSort">
        <option value="new">Newest</option>
        <option value="old">Oldest</option>
        <option value="high">Highest rated</option>
        <option value="low">Lowest rated</option>
      </select>
    </div>

    <div class="row">
      <label>
        Rating
        <select id="reviewRating">
          <option value="0">Any</option>
          ${[1, 2, 3, 4, 5]
            .map((n) => `<option>${n}</option>`)
            .join('')}
        </select>
      </label>

      <label>
        Since
        <input id="reviewDate" type="date">
      </label>
    </div>

    <div id="reviewList"></div>
  </div>
  </section>
  <aside class="panel">
    <h3>Restaurant information</h3>
    <p>${esc(e.street_address)}, ${esc(e.city_address || 'Charlottesville')} ${esc(e.zip_address || '')}</p>
    <p>Hours: ${esc(e.hours_of_operation)}</p>
    <p>Phone: ${esc(e.phone || 'Unavailable')}</p>

    <div class="tags">
      ${e.ways
        .map((w) => `<span class="tag">${esc(w)}</span>`)
        .join('')}
    </div>

    <h3>Menu</h3>

    ${e.menu
      .map((m) => `
        <div class="menu-row">
          <div>
            <strong>${esc(m.name)}${m.best ? ' ★' : ''}</strong>
            ${m.description ? `<div class="muted">${esc(m.description)}</div>` : ''}
          </div>
          <span>$${Number(m.price).toFixed(2)}</span>
        </div>
      `)
      .join('') || '<p class="muted">Menu unavailable.</p>'}
  </aside>
  </div>`;
  if (!isOwner) {
    $('#write').onclick = () =>
      current() ? reviewForm(e, mine) : auth();
  }
  if (mine)
    $('#delete').onclick = async () => {
      if (!confirm('Delete your review?')) return;
      try {
        const response = await fetch('./API/reviews.php', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            action: 'delete',
            eatery_ID: e.eatery_ID
          })
        });
        const data = await response.json();
        if (!response.ok || !data.success) {
          toast(data.error || 'Review could not be deleted.');
          return;
        }
      } catch (error) {
        console.error(error);
        toast('Unable to complete the delete request.');
        return;
      }

      // update reviews + eatery ratings + leaderboard after deleting
      try {
        const [reviewResponse, eateryRes, lbRes] = await Promise.all([
          fetch('./API/reviews.php', {cache: 'no-store'}),
          fetch('./API/eateries.php', {cache: 'no-store'}),
          fetch('./API/eateries.php?leaderboard=1', {cache: 'no-store'})
        ]);
        if (!reviewResponse.ok || !eateryRes.ok || !lbRes.ok) {
          throw new Error('Could not refresh data.');
        }
        reviews = await reviewResponse.json();
        eateries = await eateryRes.json();
        leaderboard = await lbRes.json();
        render();
        toast('Review deleted');
      } catch (error) {
        console.error(error);
        toast('Review deleted. Refresh the page to see updated data.');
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
    <label>Comments<textarea name="comments" maxlength="1500">${esc(mine?.comments || '')}</textarea></label>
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
      
  //update reviews + eatery ratings + leaderboard after saving
  const [reviewResponse, eateryRes, lbRes] = await Promise.all([
    fetch('./API/reviews.php', {cache: 'no-store'}),
    fetch('./API/eateries.php', {cache: 'no-store'}),
    fetch('./API/eateries.php?leaderboard=1', {cache: 'no-store'}),
  ]);
  if (!reviewResponse.ok) {
      $('#reviewError').textContent =
      'Could not load reviews.';;
      return;
  }

  reviews = await reviewResponse.json();
  if (eateryRes.ok) eateries = await eateryRes.json();
  if (lbRes.ok) leaderboard = await lbRes.json();
      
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
        <label>computing id<input name="computing_id" placeholder="computing id (optional)"></label>`
      }
      <label>phone<input name="phone" type="tel" maxlength="20" placeholder="phone (optional)"></label>`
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
      response = await fetch('./API/register.php', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          account_type: owner ? 'owner' : 'customer',
          username: f.get('username').toLowerCase(),
          password: f.get('password'),
          first_name: f.get('first_name'),
          middle_name: f.get('middle_name') || '',
          last_name: f.get('last_name'),
          displayname: f.get('displayname'),
          computing_id: f.get('computing_id') || '',
          phone: f.get('phone') || '',
          email: f.get('email')
        })
      });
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
  sessionStorage.setItem('hooeats.user', user);

  try {
    const revRes = await fetch('./API/reviews.php', { cache: 'no-store' });
    if (revRes.ok) reviews = await revRes.json();
  } catch (err) {
    console.error(err);
  }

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
  app.innerHTML = `<h2>My profile</h2><div class="detail"><section class="panel"><h3>${esc(a.displayname)}</h3><p class="muted">@${esc(a.username)} · ${a.is_owner ? 'Restaurant Owner' : 'UVA Student'}</p><p>${esc(a.email)}</p><form id="profileForm"><label>Display name<input name="displayname" value="${esc(a.displayname)}" maxlength="100" required></label><label>Phone number<input name="phone" value="${esc(a.phone)}" type="tel" maxlength="20"></label><button class="spaced">Save profile</button></form><button id="logout" class="outline spaced">Sign out</button></section><section class="panel"><h3>My reviews</h3>${
    a.is_owner
      ? '<p class="muted">Owner accounts manage eateries instead of posting reviews. <a href="#owner" style="text-decoration:underline;">Go to Manage</a></p>'
      : (reviews
          .filter((r) => r.reviewer === user)
          .map(
            (r) =>
              `<a href="#restaurant/${r.eatery_ID}"><strong>${esc(byId(r.eatery_ID)?.name)}</strong>${reviewMarkup({ ...r, anonymity: false })}</a>`,
          )
          .join('') || '<p class="muted">No reviews yet.</p>')
  }</section></div>`;
  $('#profileForm').onsubmit = async (ev) => {
    ev.preventDefault();
    let f = new FormData(ev.target);
    try {
      const response = await fetch('./API/profile.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          displayname: f.get('displayname'),
          phone: f.get('phone')
        })
      });
      const data = await response.json();
      if (!response.ok || !data.success) {
        toast(data.error || 'Profile could not be saved.');
        return;
      }

      accounts = accounts.filter((a) => a.username !== data.user.username);
      accounts.push(data.user);
      render();
      toast('Profile saved');
    } catch (error) {
      console.error(error);
      toast('Unable to complete the profile request.');
    }
  };
  $('#logout').onclick = logout;
}
async function logout() {
  try {
    await fetch('./API/logout.php', { method: 'POST' });
    const revRes = await fetch('./API/reviews.php', { cache: 'no-store' });
    if (revRes.ok) reviews = await revRes.json();
  } catch (err) {
    console.error(err);
  }
  user = '';
  sessionStorage.removeItem('hooeats.user');
  location.hash = 'home';
  render();
  toast('Signed out');
}
async function ownerRequest(data = null) {
  const response = await fetch('./API/owner.php', data === null
    ? { cache: 'no-store' }
    : {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data),
      });
  const result = await response.json();
  if (!response.ok) throw new Error(result.error || 'Owner request failed.');
  return result;
}
async function owner() {
  const a = current();
  if (!a) {
    app.innerHTML = '<div class="panel"><h2>Manage eateries</h2><p>Sign in to access the owner tools.</p><button id="signin">Sign in</button></div>';
    $('#signin').onclick = () => auth();
    return;
  }
  if (!a.is_owner) {
    app.innerHTML = '<div class="panel"><h2>Manage eateries</h2><p>Only restaurant owner accounts can manage eateries.</p></div>';
    return;
  }

  app.innerHTML = '<p>Loading your restaurants...</p>';
  try {
    const managed = await ownerRequest();
    if (location.hash !== '#owner' || current()?.username !== a.username) return;
    app.innerHTML = `<h2>Owner dashboard</h2>
      <div class="panel"><h3>Your managed restaurants</h3>
      ${managed.map(e => `<div class="menu-row">
        <a href="#restaurant/${e.eatery_ID}">${esc(e.name)}</a>
        <button data-edit="${e.eatery_ID}">Edit restaurant</button>
        <button data-menu="${e.eatery_ID}">Manage menu</button>
      </div>`).join('') || '<p class="muted">No assigned restaurants.</p>'}
      <button class="spaced" id="newEatery">Add restaurant</button></div>`;
    $('#newEatery').onclick = () => ownerForm();
    document.querySelectorAll('[data-edit]').forEach(b => {
      b.onclick = () => ownerForm(managed.find(e => e.eatery_ID === Number(b.dataset.edit)));
    });
    document.querySelectorAll('[data-menu]').forEach(b => {
      b.onclick = () => ownerMenu(managed.find(e => e.eatery_ID === Number(b.dataset.menu)));
    });
  } catch (error) {
    if (location.hash === '#owner') app.innerHTML = `<p class="error">${esc(error.message)}</p>`;
  }
}

function ownerForm(e) {
  openModal(`<h2>${e ? 'Edit' : 'Add'} eatery</h2>
    <form id="ownerForm">
      <label>Name<input name="name" required maxlength="100" value="${esc(e?.name || '')}"></label>
      <label>Cuisine<input name="cuisine" required maxlength="100" value="${esc(e?.type_of_cuisine || '')}"></label>
      <label>Street address<input name="address" required maxlength="255" value="${esc(e?.street_address || '')}"></label>
      <label>City<input name="city" required maxlength="100" value="${esc(e?.city_address || 'Charlottesville')}"></label>
      <label>ZIP code<input name="zip" required maxlength="10" value="${esc(e?.zip_address || '')}"></label>
      <label>Phone<input name="phone" maxlength="20" value="${esc(e?.phone_number || '')}"></label>
      <label>Hours<input name="hours" required maxlength="255" value="${esc(e?.hours_of_operation || '')}"></label>
      <label>Price tier<select name="price">${options(['1', '2', '3', '4'], String(e?.price_level || 2))}</select></label>
      <label>Distance (mi)<input name="distance" type="number" min="0" max="9999.99" step=".01" required value="${e?.distance_from_rotunda ?? 0}"></label>
      ${['Dine-in', 'Pickup', 'Delivery'].map(w => `<label><input type="checkbox" name="ways" value="${w}" ${e?.ways.includes(w) ? 'checked' : ''}> ${w}</label>`).join('')}
      <p class="error" id="ownerError"></p>
      <button class="full spaced">Save eatery</button>
    </form>`);

  $('#ownerForm').onsubmit = async ev => {
    ev.preventDefault();
    const f = new FormData(ev.target);
    const button = ev.target.querySelector('button');
    button.disabled = true;
    try {
      await ownerRequest({
        action: e ? 'update_eatery' : 'create_eatery',
        eatery_ID: e?.eatery_ID,
        name: f.get('name'),
        type_of_cuisine: f.get('cuisine'),
        street_address: f.get('address'),
        city_address: f.get('city'),
        zip_address: f.get('zip'),
        phone_number: f.get('phone'),
        hours_of_operation: f.get('hours'),
        price_level: Number(f.get('price')),
        distance_from_rotunda: Number(f.get('distance')),
        ways: f.getAll('ways'),
      });
      modal.close();
      toast('Restaurant saved');
      await initialize();
    } catch (error) {
      $('#ownerError').textContent = error.message;
      button.disabled = false;
    }
  };
}
function ownerMenu(e) {
  openModal(`<h2>${esc(e.name)} — Menu</h2>
    ${e.menu.map(m => `<div class="menu-row">
      <span>${esc(m.name)} — $${Number(m.price).toFixed(2)} ${m.best ? ' · Best seller' : ''}</span>
      <button data-item-edit="${m.menu_item_ID}">Edit</button>
      <button class="danger" data-item-delete="${m.menu_item_ID}">Delete</button>
    </div>`).join('') || '<p>No menu items yet.</p>'}
    <p class="error" id="menuError"></p>
    <button class="spaced" id="addItem">Add menu item</button>`);
  $('#addItem').onclick = () => ownerMenuForm(e);
  document.querySelectorAll('[data-item-edit]').forEach(b => {
    b.onclick = () => ownerMenuForm(e, e.menu.find(m => m.menu_item_ID === Number(b.dataset.itemEdit)));
  });
  document.querySelectorAll('[data-item-delete]').forEach(b => {
    b.onclick = async () => {
      if (!confirm('Delete this menu item?')) return;
      b.disabled = true;
      try {
        await ownerRequest({ action: 'delete_menu_item', eatery_ID: e.eatery_ID, menu_item_ID: Number(b.dataset.itemDelete) });
        modal.close();
        toast('Menu item deleted');
        await initialize();
      } catch (error) {
        $('#menuError').textContent = error.message;
        b.disabled = false;
      }
    };
  });
}

function ownerMenuForm(e, m) {
  modal.close();
  openModal(`<h2>${m ? 'Edit' : 'Add'} menu item</h2>
    <form id="menuForm">
      <label>Name<input name="name" required maxlength="100" value="${esc(m?.name || '')}"></label>
      <label>Price<input name="price" type="number" min="0" max="99999999.99" step=".01" required value="${m?.price ?? ''}"></label>
      <label>Description<textarea name="description" maxlength="6000">${esc(m?.description || '')}</textarea></label>
      <label><input name="best" type="checkbox" ${m?.best ? 'checked' : ''}> Best seller</label>
      <p class="error" id="menuError"></p>
      <button class="full spaced">Save menu item</button>
    </form>`);
  $('#menuForm').onsubmit = async ev => {
    ev.preventDefault();
    const f = new FormData(ev.target);
    const button = ev.target.querySelector('button');
    button.disabled = true;
    try {
      await ownerRequest({
        action: 'save_menu_item',
        eatery_ID: e.eatery_ID,
        menu_item_ID: m?.menu_item_ID,
        name: f.get('name'),
        price: Number(f.get('price')),
        description: f.get('description'),
        best: f.has('best'),
      });
      modal.close();
      toast('Menu item saved');
      await initialize();
    } catch (error) {
      $('#menuError').textContent = error.message;
      button.disabled = false;
    }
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
    const [eateryResponse, lbResponse, reviewResponse, meResponse] = await Promise.all([
      fetch('./API/eateries.php'),
      fetch('./API/eateries.php?leaderboard=1'),
      fetch('./API/reviews.php'),
      fetch('./API/me.php', { cache: 'no-store' })
    ]);

    if (!eateryResponse.ok || !reviewResponse.ok) {
      throw new Error('Failed to load data');
    }

    eateries = await eateryResponse.json();
    leaderboard = lbResponse.ok ? await lbResponse.json() : [];
    reviews = await reviewResponse.json();

    if (meResponse.ok) {
      const meData = await meResponse.json();
      if (meData.user) {
        accounts = accounts.filter((a) => a.username !== meData.user.username);
        accounts.push(meData.user);
        user = meData.user.username;
        sessionStorage.setItem('hooeats.user', user);
      } else {
        user = '';
        sessionStorage.removeItem('hooeats.user');
      }
    }

    render();

    console.log(`Loaded ${eateries.length} restaurants`);
    console.log(`Loaded ${reviews.length} reviews`);

  } catch (error) {
    console.error(error);
    app.textContent = 'Unable to load data.';
  }
}
initialize();

