// Sample records for demo mode. Every name, serial number and order is made up.
export const products = [
  { id: 'p1', name: 'Lenovo ThinkPad T14', category: 'Notebooks', price: 1450.0, image: 'thinkpad_t14.jpg' },
  { id: 'p2', name: 'Apple MacBook Pro 14"', category: 'Notebooks', price: 2399.0, image: 'macbook_pro_14.jpg' },
  { id: 'p3', name: 'Dell UltraSharp U2723QE', category: 'Monitors', price: 689.99, image: 'dell_u2723qe.jpg' },
  { id: 'p4', name: 'Dell WD19S Dock', category: 'Docking', price: 279.0, image: 'dell_wd19s.jpg' },
  { id: 'p5', name: 'Logitech MX Master 3S', category: 'Accessories', price: 129.99, image: 'mx_master_3s.jpg' },
  { id: 'p6', name: 'Jabra Evolve2 65', category: 'Audio', price: 329.0, image: 'jabra_evolve2.jpg' },
  { id: 'p7', name: 'iPhone 15 128GB', category: 'Phones', price: 1129.0, image: 'iphone_15.jpg' },
  { id: 'p8', name: 'Logitech MX Keys', category: 'Accessories', price: 139.99, image: 'mx_keys.jpg' },
];

// quantity = items still waiting to be received (it goes down as items are confirmed).
export const orders = [
  { id: 'o1', order_id: 'PO-2041', order_group_id: 'PO-2041', customer_order_id: 'REQ-118', product_id: 'p1', quantity: 2, order_date: '2026-09-08', ordered_by: 'IT Operations', comment: 'New hires, October intake' },
  { id: 'o2', order_id: 'PO-2041', order_group_id: 'PO-2041', customer_order_id: 'REQ-118', product_id: 'p4', quantity: 1, order_date: '2026-09-08', ordered_by: 'IT Operations', comment: 'New hires, October intake' },
  { id: 'o3', order_id: 'PO-2041', order_group_id: 'PO-2041', customer_order_id: 'REQ-118', product_id: 'p5', quantity: 0, order_date: '2026-09-08', ordered_by: 'IT Operations', comment: 'New hires, October intake' },
  { id: 'o4', order_id: 'PO-2056', order_group_id: 'PO-2056', customer_order_id: 'REQ-124', product_id: 'p3', quantity: 3, order_date: '2026-09-19', ordered_by: 'Facilities', comment: 'Boardroom and hot desks, 4th floor' },
  { id: 'o5', order_id: 'PO-2056', order_group_id: 'PO-2056', customer_order_id: 'REQ-124', product_id: 'p8', quantity: 2, order_date: '2026-09-19', ordered_by: 'Facilities', comment: 'Boardroom and hot desks, 4th floor' },
  { id: 'o6', order_id: 'PO-2063', order_group_id: 'PO-2063', customer_order_id: 'REQ-131', product_id: 'p2', quantity: 1, order_date: '2026-10-02', ordered_by: 'Design Team', comment: 'Replacement for 2019 models' },
  { id: 'o7', order_id: 'PO-2063', order_group_id: 'PO-2063', customer_order_id: 'REQ-131', product_id: 'p6', quantity: 0, order_date: '2026-10-02', ordered_by: 'Design Team', comment: 'Replacement for 2019 models' },
  { id: 'o8', order_id: 'PO-2077', order_group_id: 'PO-2077', customer_order_id: 'REQ-140', product_id: 'p7', quantity: 4, order_date: '2026-10-14', ordered_by: 'Sales', comment: 'Field sales phone refresh' },
  { id: 'o9', order_id: 'PO-2082', order_group_id: 'PO-2082', customer_order_id: 'REQ-142', product_id: 'p1', quantity: 5, order_date: '2026-10-21', ordered_by: 'IT Operations', comment: 'Spare pool for the job sites' },
  { id: 'o10', order_id: 'PO-2082', order_group_id: 'PO-2082', customer_order_id: 'REQ-142', product_id: 'p6', quantity: 3, order_date: '2026-10-21', ordered_by: 'IT Operations', comment: 'Spare pool for the job sites' },
];

export const confirmedItems = [
  { id: 'c1', order_id: 'o1', serial_number: 'PF4KX2A1', item_comment: '', confirmed_at: '2026-09-15T14:10:00Z' },
  { id: 'c2', order_id: 'o1', serial_number: 'PF4KX2B7', item_comment: 'Box slightly damaged, unit fine', confirmed_at: '2026-09-15T14:12:00Z' },
  { id: 'c3', order_id: 'o1', serial_number: 'PF4KX2C3', item_comment: '', confirmed_at: '2026-09-15T14:13:00Z' },
  { id: 'c4', order_id: 'o2', serial_number: 'CN0WD19S-8841', item_comment: '', confirmed_at: '2026-09-16T10:02:00Z' },
  { id: 'c5', order_id: 'o2', serial_number: 'CN0WD19S-8842', item_comment: '', confirmed_at: '2026-09-16T10:03:00Z' },
  { id: 'c6', order_id: 'o3', serial_number: '2214LZ0A91', item_comment: '', confirmed_at: '2026-09-16T10:20:00Z' },
  { id: 'c7', order_id: 'o3', serial_number: '2214LZ0A92', item_comment: '', confirmed_at: '2026-09-16T10:21:00Z' },
  { id: 'c8', order_id: 'o3', serial_number: '2214LZ0A93', item_comment: '', confirmed_at: '2026-09-16T10:21:30Z' },
  { id: 'c9', order_id: 'o4', serial_number: 'CN-0U27-71F2', item_comment: '', confirmed_at: '2026-09-29T15:40:00Z' },
  { id: 'c10', order_id: 'o6', serial_number: 'C02FK1Q3MD6T', item_comment: 'Needs MDM enrolment', confirmed_at: '2026-10-09T13:00:00Z' },
  { id: 'c11', order_id: 'o7', serial_number: 'JB65-3301-7Q', item_comment: '', confirmed_at: '2026-10-09T13:05:00Z' },
  { id: 'c12', order_id: 'o7', serial_number: 'JB65-3301-7R', item_comment: '', confirmed_at: '2026-10-09T13:06:00Z' },
];

export const deployedItems = [
  { id: 'd1', confirmed_item_id: 'c1', deployed_by: 'A. Chen', deployment_location: 'Head office, desk 4-12', deployed_at: '2026-09-22T13:00:00Z' },
  { id: 'd2', confirmed_item_id: 'c4', deployed_by: 'A. Chen', deployment_location: 'Head office, desk 4-12', deployed_at: '2026-09-22T13:05:00Z' },
  { id: 'd3', confirmed_item_id: 'c6', deployed_by: 'A. Chen', deployment_location: 'Head office, desk 4-12', deployed_at: '2026-09-22T13:06:00Z' },
  { id: 'd4', confirmed_item_id: 'c2', deployed_by: 'M. Patel', deployment_location: 'Job site, Vaughan trailer', deployed_at: '2026-10-01T16:30:00Z' },
  { id: 'd5', confirmed_item_id: 'c9', deployed_by: 'M. Patel', deployment_location: 'Boardroom 4A', deployed_at: '2026-10-03T12:00:00Z' },
  { id: 'd6', confirmed_item_id: 'c11', deployed_by: 'R. Silva', deployment_location: 'Design studio, desk 2-05', deployed_at: '2026-10-12T14:20:00Z' },
];
