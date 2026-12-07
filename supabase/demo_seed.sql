-- Made-up sample data for the Order Management App demo.
-- Every product, name, serial number and order here is invented. No real company or client data.
-- Run after demo_setup.sql: SQL Editor > New query > paste > Run. Running it again resets the demo data.

delete from public.deployed_items;
delete from public.confirmed_items;
delete from public.orders;
delete from public.products;

insert into public.products (id, name, category, price, image) values
  ('9f82e32e-6b6e-4f62-adaf-76d4341abeed', 'Lenovo ThinkPad T14', 'Notebooks', 1450, null),
  ('a1fe1cfc-8f38-4533-a147-fbea87c5f708', 'Apple MacBook Pro 14"', 'Notebooks', 2399, null),
  ('73bacfb6-41be-401a-a335-d9a988fedc3d', 'Dell UltraSharp U2723QE', 'Monitors', 689.99, null),
  ('f0327220-13aa-44ac-a6a2-16e9e24319d0', 'Dell WD19S Dock', 'Docking', 279, null),
  ('c538544c-bb93-45c3-aa65-b9eaa2d91b76', 'Logitech MX Master 3S', 'Accessories', 129.99, null),
  ('ab819023-5f19-451a-ad99-2873175e7afc', 'Jabra Evolve2 65', 'Audio', 329, null),
  ('94f9dace-d017-4fac-a2bd-345f76acc69c', 'iPhone 15 128GB', 'Phones', 1129, null),
  ('841c7eca-c11d-44a3-a1e8-4d2ca06c1204', 'Logitech MX Keys', 'Accessories', 139.99, null);

-- quantity = items still waiting to be received
insert into public.orders (id, order_group_id, order_id, customer_order_id, product_id, quantity, order_date, ordered_by, comment) values
  ('56425cf7-ad0e-48e3-a4ef-dea0b2d2b0a1', '989f86bf-2cf6-42e6-aa4f-cd3a08a0cfa7', 'PO-2041', 'REQ-118', '9f82e32e-6b6e-4f62-adaf-76d4341abeed', 2, '2026-09-08', 'IT Operations', 'New hires, October intake'),
  ('71104a13-8edb-447c-a8ab-5d509816e979', '989f86bf-2cf6-42e6-aa4f-cd3a08a0cfa7', 'PO-2041', 'REQ-118', 'f0327220-13aa-44ac-a6a2-16e9e24319d0', 1, '2026-09-08', 'IT Operations', 'New hires, October intake'),
  ('e3dbe223-4e67-41af-ab32-294cb1fc6b68', '989f86bf-2cf6-42e6-aa4f-cd3a08a0cfa7', 'PO-2041', 'REQ-118', 'c538544c-bb93-45c3-aa65-b9eaa2d91b76', 0, '2026-09-08', 'IT Operations', 'New hires, October intake'),
  ('b9f4dbd2-df22-4708-ad5b-80418c838fa6', '264787b8-540e-4c6b-a779-e44ee8a1cbff', 'PO-2056', 'REQ-124', '73bacfb6-41be-401a-a335-d9a988fedc3d', 3, '2026-09-19', 'Facilities', 'Boardroom and hot desks, 4th floor'),
  ('e8b62a20-0a8d-49e1-ad62-323985d4322f', '264787b8-540e-4c6b-a779-e44ee8a1cbff', 'PO-2056', 'REQ-124', '841c7eca-c11d-44a3-a1e8-4d2ca06c1204', 2, '2026-09-19', 'Facilities', 'Boardroom and hot desks, 4th floor'),
  ('b57741e1-5057-4ae8-a4b7-eb732aa8dcc4', '86c21762-4a1a-44b8-adf4-f90f4bf4f227', 'PO-2063', 'REQ-131', 'a1fe1cfc-8f38-4533-a147-fbea87c5f708', 1, '2026-10-02', 'Design Team', 'Replacement for 2019 models'),
  ('096300ca-ef43-42c7-a3c9-70a17a5f7756', '86c21762-4a1a-44b8-adf4-f90f4bf4f227', 'PO-2063', 'REQ-131', 'ab819023-5f19-451a-ad99-2873175e7afc', 0, '2026-10-02', 'Design Team', 'Replacement for 2019 models'),
  ('313122a0-3ef8-4e9e-aedd-9890026e7e39', '9b55363b-d2a6-4448-ad73-31df25423011', 'PO-2077', 'REQ-140', '94f9dace-d017-4fac-a2bd-345f76acc69c', 4, '2026-10-14', 'Sales', 'Field sales phone refresh'),
  ('82470a9c-d6ba-4fed-a2fe-0ffc32b9bc94', '504ec5b7-6087-4799-a199-4a983e59821f', 'PO-2082', 'REQ-142', '9f82e32e-6b6e-4f62-adaf-76d4341abeed', 5, '2026-10-21', 'IT Operations', 'Spare pool for the job sites'),
  ('fe9e3a0b-7405-4849-a138-68e0d1394261', '504ec5b7-6087-4799-a199-4a983e59821f', 'PO-2082', 'REQ-142', 'ab819023-5f19-451a-ad99-2873175e7afc', 3, '2026-10-21', 'IT Operations', 'Spare pool for the job sites');

insert into public.confirmed_items (id, order_id, serial_number, item_comment, confirmed_at) values
  ('e2c70cec-3339-4d44-a69e-12b84409c9c2', '56425cf7-ad0e-48e3-a4ef-dea0b2d2b0a1', 'PF4KX2A1', null, '2026-09-15T14:10:00Z'),
  ('c0497bd5-2ddc-477f-a05e-3a6dfee57108', '56425cf7-ad0e-48e3-a4ef-dea0b2d2b0a1', 'PF4KX2B7', 'Box slightly damaged, unit fine', '2026-09-15T14:12:00Z'),
  ('f50e4d7d-de2c-454a-a25b-93876fd537db', '56425cf7-ad0e-48e3-a4ef-dea0b2d2b0a1', 'PF4KX2C3', null, '2026-09-15T14:13:00Z'),
  ('4ba6a173-46a7-41d1-a2c8-4eb79e9a02f3', '71104a13-8edb-447c-a8ab-5d509816e979', 'CN0WD19S-8841', null, '2026-09-16T10:02:00Z'),
  ('c0103fac-e7d7-45b8-a382-2b5159a7d566', '71104a13-8edb-447c-a8ab-5d509816e979', 'CN0WD19S-8842', null, '2026-09-16T10:03:00Z'),
  ('ecef5c87-afbb-4ccc-a6e7-f6a0ef6a3b3e', 'e3dbe223-4e67-41af-ab32-294cb1fc6b68', '2214LZ0A91', null, '2026-09-16T10:20:00Z'),
  ('1b155df7-1f29-4bff-aaf9-d1e89a843b86', 'e3dbe223-4e67-41af-ab32-294cb1fc6b68', '2214LZ0A92', null, '2026-09-16T10:21:00Z'),
  ('23bbe80c-f5db-4d6d-a8c0-a4de2da69784', 'e3dbe223-4e67-41af-ab32-294cb1fc6b68', '2214LZ0A93', null, '2026-09-16T10:21:30Z'),
  ('d369ce61-e83e-4108-ab53-fbf8d6c722bd', 'b9f4dbd2-df22-4708-ad5b-80418c838fa6', 'CN-0U27-71F2', null, '2026-09-29T15:40:00Z'),
  ('1150da45-224f-4d23-a106-8aac225e3a7e', 'b57741e1-5057-4ae8-a4b7-eb732aa8dcc4', 'C02FK1Q3MD6T', 'Needs MDM enrolment', '2026-10-09T13:00:00Z'),
  ('70061972-c34d-44e8-a2bd-a811e437b05f', '096300ca-ef43-42c7-a3c9-70a17a5f7756', 'JB65-3301-7Q', null, '2026-10-09T13:05:00Z'),
  ('ae1157e4-227f-46bd-a0e3-ab6f75d4f0d2', '096300ca-ef43-42c7-a3c9-70a17a5f7756', 'JB65-3301-7R', null, '2026-10-09T13:06:00Z');

insert into public.deployed_items (id, confirmed_item_id, deployed_by, deployment_location, deployed_at) values
  ('ac9af70b-fc24-4fcb-aae1-500fdf537f46', 'e2c70cec-3339-4d44-a69e-12b84409c9c2', 'A. Chen', 'Head office, desk 4-12', '2026-09-22T13:00:00Z'),
  ('b0196134-14f1-45b3-a35b-faf1ec115be2', '4ba6a173-46a7-41d1-a2c8-4eb79e9a02f3', 'A. Chen', 'Head office, desk 4-12', '2026-09-22T13:05:00Z'),
  ('8e7c1e11-f95e-4d63-a7c1-a876b531b044', 'ecef5c87-afbb-4ccc-a6e7-f6a0ef6a3b3e', 'A. Chen', 'Head office, desk 4-12', '2026-09-22T13:06:00Z'),
  ('b8bc5966-34ff-431a-a9bf-40a2b0593c22', 'c0497bd5-2ddc-477f-a05e-3a6dfee57108', 'M. Patel', 'Job site, Vaughan trailer', '2026-10-01T16:30:00Z'),
  ('4bea30a7-482a-4d3c-a3d5-a4559f2db353', 'd369ce61-e83e-4108-ab53-fbf8d6c722bd', 'M. Patel', 'Boardroom 4A', '2026-10-03T12:00:00Z'),
  ('7173a998-406b-4ba7-a809-6937c95fd6e0', '70061972-c34d-44e8-a2bd-a811e437b05f', 'R. Silva', 'Design studio, desk 2-05', '2026-10-12T14:20:00Z');

-- Check: 8 products, 10 order lines, 12 received items, 6 deployed
select (select count(*) from public.products) as products, (select count(*) from public.orders) as order_lines,
       (select count(*) from public.confirmed_items) as received, (select count(*) from public.deployed_items) as deployed;
