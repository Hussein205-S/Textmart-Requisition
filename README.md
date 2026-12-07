# Textmart Orders & Deliveries — first interface prototype

This is a separate application foundation for Textmart. It is not FuelTrack and contains no FuelTrack code or data.

## Run locally
1. Install Node.js (LTS).
2. Extract this folder.
3. Run `npm install`.
4. Run `npm run dev`.

## Current prototype
- Role preview for Supplier Management, Our Accounts / Head Office, Textmart Head Office and Branch.
- 18 branch names.
- CTN ordering and pack-size conversions.
- Product catalogue based on the supplied flavour list.
- Requisition submission and approval/delivery demo flow.
- Supplier-only carton price setup.
- Delivery-value and central payment ledger preview.
- Branch view does not show financial statements or outstanding balances.

## Important limitations
This first version is a browser-only demonstration. It stores data in localStorage and is not a live multi-user system. Do not use it for real orders, invoices, payments or confidential data.

Before production:
- Create a NEW Supabase project dedicated to Textmart.
- Apply and review `supabase/schema.sql`, then implement row-level security (RLS) for every table.
- Replace demo role switching with Supabase Auth and assigned roles.
- Add secure file storage for delivery-note images and payment evidence.
- Implement server-side invoice snapshots, immutable payment ledger, audit trail and reconciliation.
- Configure a NEW GitHub repository and a NEW Netlify site; do not connect or modify FuelTrack.

No product prices are prefilled. Supplier Management must enter the actual agreed selling price per carton.
