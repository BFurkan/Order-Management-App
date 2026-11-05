// Demo mode: an in-memory stand-in for Supabase with sample data only.
// Used when REACT_APP_DEMO=true, so the app runs with no database and no real records.
import { products, orders, confirmedItems, deployedItems } from './sampleData';

const db = {
  products: products.map((r) => ({ ...r })),
  orders: orders.map((r) => ({ ...r })),
  confirmed_items: confirmedItems.map((r) => ({ ...r })),
  deployed_items: deployedItems.map((r) => ({ ...r })),
};

const uid = () =>
  'demo-' + Math.random().toString(16).slice(2, 10) + Date.now().toString(16).slice(-4);
const byId = (table, id) => db[table].find((r) => r.id === id) || null;

// Attach related rows the way Supabase's embedded selects do.
function withProduct(order) {
  return order ? { ...order, product: byId('products', order.product_id) } : null;
}
function withOrder(ci) {
  return ci ? { ...ci, order: withProduct(byId('orders', ci.order_id)) } : null;
}
function expand(table, row) {
  if (table === 'orders') return withProduct(row);
  if (table === 'confirmed_items') return withOrder(row);
  if (table === 'deployed_items')
    return { ...row, confirmed_item: withOrder(byId('confirmed_items', row.confirmed_item_id)) };
  return { ...row };
}
const getPath = (obj, path) => path.split('.').reduce((v, k) => (v == null ? v : v[k]), obj);

class Query {
  constructor(table) {
    this.table = table;
    this.filters = [];
    this.action = 'select';
    this.payload = null;
    this.opts = {};
    this.orderBy = null;
    this.max = null;
    this.one = false;
  }
  select(_cols, opts = {}) { if (this.action === 'select') this.opts = opts; this.returnRows = true; return this; }
  insert(rows) { this.action = 'insert'; this.payload = Array.isArray(rows) ? rows : [rows]; return this; }
  update(values) { this.action = 'update'; this.payload = values; return this; }
  upsert(rows) { return this.insert(rows); }
  delete() { this.action = 'delete'; return this; }
  eq(c, v) { this.filters.push((r) => getPath(r, c) === v); return this; }
  neq(c, v) { this.filters.push((r) => getPath(r, c) !== v); return this; }
  gt(c, v) { this.filters.push((r) => getPath(r, c) > v); return this; }
  gte(c, v) { this.filters.push((r) => getPath(r, c) >= v); return this; }
  lt(c, v) { this.filters.push((r) => getPath(r, c) < v); return this; }
  lte(c, v) { this.filters.push((r) => getPath(r, c) <= v); return this; }
  in(c, vs) { this.filters.push((r) => vs.includes(getPath(r, c))); return this; }
  is(c, v) { this.filters.push((r) => (getPath(r, c) ?? null) === v); return this; }
  ilike(c, p) {
    const re = new RegExp('^' + p.replace(/[.*+?^${}()|[\]\\]/g, '\\$&').replace(/%/g, '.*') + '$', 'i');
    this.filters.push((r) => re.test(String(getPath(r, c) ?? '')));
    return this;
  }
  order(c, { ascending = true } = {}) { this.orderBy = { c, ascending }; return this; }
  limit(n) { this.max = n; return this; }
  range(a, b) { this.from_ = a; this.max = b - a + 1; return this; }
  single() { this.one = true; return this; }
  maybeSingle() { this.one = true; this.maybe = true; return this; }

  run() {
    const rows = db[this.table];
    if (!rows) return { data: null, error: { message: `Unknown table ${this.table}` } };
    const match = (r) => this.filters.every((f) => f(expand(this.table, r)));

    if (this.action === 'insert') {
      if (this.table === 'deployed_items') {
        const dup = this.payload.find((p) => rows.some((r) => r.confirmed_item_id === p.confirmed_item_id));
        if (dup) return { data: null, error: { code: '23505', message: 'This item is already deployed.' } };
      }
      const now = new Date().toISOString();
      const added = this.payload.map((p) => ({ id: uid(), created_at: now, ...p }));
      rows.push(...added);
      return { data: added, error: null };
    }
    if (this.action === 'update') {
      const changed = rows.filter(match);
      changed.forEach((r) => Object.assign(r, this.payload));
      return { data: changed, error: null };
    }
    if (this.action === 'delete') {
      db[this.table] = rows.filter((r) => !match(r));
      return { data: null, error: null };
    }

    let out = rows.filter(match).map((r) => expand(this.table, r));
    if (this.orderBy) {
      const { c, ascending } = this.orderBy;
      out.sort((a, b) => (a[c] > b[c] ? 1 : a[c] < b[c] ? -1 : 0) * (ascending ? 1 : -1));
    }
    if (this.from_) out = out.slice(this.from_);
    if (this.max != null) out = out.slice(0, this.max);
    if (this.opts.head) return { data: { count: out.length }, count: out.length, error: null };
    if (this.one) {
      if (out.length === 0)
        return this.maybe ? { data: null, error: null } : { data: null, error: { code: 'PGRST116', message: 'No rows found' } };
      return { data: out[0], error: null };
    }
    return { data: out, count: out.length, error: null };
  }
  then(resolve, reject) {
    return new Promise((r) => setTimeout(r, 120)).then(() => this.run()).then(resolve, reject);
  }
}

// The database functions the pages call, computed from the sample data.
const deployedCount = (ciIds) => db.deployed_items.filter((d) => ciIds.includes(d.confirmed_item_id)).length;
const rpcs = {
  get_dashboard_stats: () => [{
    total_orders: db.orders.length,
    total_confirmed: db.confirmed_items.length,
    total_deployed: db.deployed_items.length,
  }],
  get_popular_products: () =>
    db.products
      .map((p) => ({ name: p.name, orderCount: db.orders.filter((o) => o.product_id === p.id).reduce((s, o) => s + (o.quantity || 0), 0) }))
      .sort((a, b) => b.orderCount - a.orderCount)
      .slice(0, 5),
  get_inventory_summary: () =>
    db.products.map((p) => {
      const os = db.orders.filter((o) => o.product_id === p.id);
      const cis = db.confirmed_items.filter((ci) => os.some((o) => o.id === ci.order_id)).map((ci) => ci.id);
      const dep = deployedCount(cis);
      return {
        id: p.id, name: p.name, category: p.category, image: p.image,
        total_ordered: os.reduce((s, o) => s + (o.quantity || 0), 0) + cis.length,
        total_confirmed: cis.length, total_deployed: dep, in_stock: cis.length - dep,
      };
    }),
  get_comprehensive_orders: () => {
    const out = [];
    db.orders.forEach((o) => {
      const p = byId('products', o.product_id) || {};
      const cis = db.confirmed_items.filter((ci) => ci.order_id === o.id);
      out.push({
        record_type: 'order', order_id: o.order_id || o.id, product_id: p.id, product_name: p.name, category: p.category,
        image: p.image, quantity: o.quantity + cis.length, confirmed_quantity: cis.length,
        deployed_quantity: deployedCount(cis.map((c) => c.id)),
        serial_numbers: cis.map((c) => c.serial_number).join(', '), order_date: o.order_date,
        confirm_date: null, deploy_date: null, ordered_by: o.ordered_by, location: null, site: null,
        managed_by: null, comment: o.comment, item_comment: null,
      });
    });
    db.deployed_items.forEach((d) => {
      const ci = byId('confirmed_items', d.confirmed_item_id) || {};
      const o = byId('orders', ci.order_id) || {};
      const p = byId('products', o.product_id) || {};
      out.push({
        record_type: 'deployed', order_id: o.order_id || o.id, product_id: p.id, product_name: p.name, category: p.category,
        image: p.image, quantity: 1, confirmed_quantity: null, deployed_quantity: null, serial_numbers: ci.serial_number,
        order_date: o.order_date, confirm_date: ci.confirmed_at, deploy_date: d.deployed_at, ordered_by: o.ordered_by,
        location: d.deployment_location, site: null, managed_by: d.deployed_by, comment: o.comment, item_comment: ci.item_comment,
      });
    });
    return out;
  },
};

// Product pictures: a simple generated tile, so no image hosting is needed.
const COLORS = { Notebooks: '#37474f', Monitors: '#455a64', Accessories: '#546e7a', Phones: '#607d8b', Docking: '#78909c', Audio: '#4e6a78' };
function tile(name) {
  const p = db.products.find((x) => x.image === name) || {};
  const label = (p.name || name).split(' ').slice(0, 2).join(' ');
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="320" height="240"><rect width="100%" height="100%" fill="${COLORS[p.category] || '#546e7a'}"/><text x="50%" y="46%" font-family="Arial" font-size="26" fill="#eceff1" text-anchor="middle">${label}</text><text x="50%" y="62%" font-family="Arial" font-size="16" fill="#b0bec5" text-anchor="middle">${p.category || ''}</text></svg>`;
  return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
}

const demoUser = { id: 'demo-user', email: 'demo@example.com', user_metadata: { name: 'Demo user' } };
let session = { user: demoUser };
const listeners = new Set();

export const mockSupabase = {
  from: (table) => new Query(table),
  rpc: async (name) => {
    await new Promise((r) => setTimeout(r, 120));
    return rpcs[name] ? { data: rpcs[name](), error: null } : { data: null, error: { message: `Unknown function ${name}` } };
  },
  storage: { from: () => ({ getPublicUrl: (name) => ({ data: { publicUrl: tile(name) } }) }) },
  auth: {
    getSession: async () => ({ data: { session }, error: null }),
    getUser: async () => ({ data: { user: session?.user ?? null }, error: null }),
    onAuthStateChange: (cb) => {
      listeners.add(cb);
      return { data: { subscription: { unsubscribe: () => listeners.delete(cb) } } };
    },
    signInWithPassword: async () => {
      session = { user: demoUser };
      listeners.forEach((cb) => cb('SIGNED_IN', session));
      return { data: { user: demoUser, session }, error: null };
    },
    signOut: async () => {
      session = null;
      listeners.forEach((cb) => cb('SIGNED_OUT', null));
      return { error: null };
    },
  },
};
