# Cedris Storefront

This is the Cedris custom-printing storefront with a Supabase-backed catalog, customer requests, reviews, and owner dashboard.

## 🌐 Live Website
**https://victormadeit.github.io/cedris/**

## 🚀 Automated Deployment

This project uses GitHub Actions for automated deployment to GitHub Pages. Every time you push code to the `main` branch, your website is automatically updated!

### How it works:
1. **Push code** to main branch
2. **GitHub Actions** automatically builds and deploys
3. **Live website** updates within minutes
4. **Zero manual work** required!

### Development Workflow:
```bash
# Make your changes to HTML, CSS, JS files
# Then commit and push:

git add .
git commit -m "Description of your changes"
git push

# That's it! Your changes will be live automatically!
```

## What's Working

✅ **Homepage** - Fully functional with hero slideshow and product showcase  
✅ **Our Designs** - Supabase products with the existing local design gallery as a fallback
✅ **Design Editor** - Interactive mockup editor for custom designs  
✅ **Order System** - Customer order requests saved to Supabase
✅ **Contact Page** - Supabase messages, moderated reviews, and social links
✅ **About Page** - Company information  
✅ **Responsive Design** - Works on all devices  
✅ **Owner Dashboard** - Products, orders, messages, and review moderation

## Features

- **Supabase Backend** - Public catalog reads and customer submissions protected by Row Level Security
- **Local Storage** - Customizer drafts and checkout handoff are kept in the current browser
- **Interactive Design Tool** - Drag-and-drop design editor with:
  - Custom text with fonts and colors
  - Image upload and positioning  
  - Product color tinting
  - Undo/Redo functionality
- **Order Management** - Store orders in Supabase; prices remain estimates until Cedris confirms them
- **Product Catalog** - Supabase products with the existing local design gallery as a fallback

## File Structure

```
├── index.html          # Homepage with hero and features
├── designs.html        # Supabase catalog with local gallery fallback
├── design-yourself.html # Interactive design editor
├── order.html          # Order request form
├── contact.html        # Contact messages, moderated reviews, and social links
├── admin.html          # Owner-only Supabase dashboard
├── supabase-config.js  # Public Supabase client configuration
├── supabase-setup.sql  # Database, RLS, and Storage setup
├── about.html          # Company information
├── styles.css          # All styling
├── theme.js            # Shared theme toggle
├── favicon.png         # Site icon
├── logo.png           # Company logo
├── .github/
│   └── workflows/
│       └── deploy.yml  # Automated deployment configuration
└── [product images]    # All design showcase images
```

## Supabase Setup

1. Open the Supabase SQL Editor for the Cedris project and run `supabase-setup.sql`.
2. In **Authentication → Users**, create the owner's account. In that user's server-managed **app_metadata**, set `role` to `admin`, then sign in again at `admin.html`.
3. Deploy the site over HTTPS. `supabase-config.js` loads Supabase JS v2 from jsDelivr and uses the project's publishable key; it does not contain a service-role key.
4. The `product-images` bucket accepts PNG files up to 10 MB. Product reads and approved review reads are public. Customer requests can only be inserted publicly; order, message, and comment management is restricted by RLS to users with the admin app-metadata claim.
5. Add products in `admin.html`. If the products table is empty or unavailable, the storefront continues to show its local products/designs.

Order totals submitted by a browser are estimates and must be checked by Cedris before confirming a price or accepting payment. The site does not process payments.

## Key Changes Made

1. **Database-backed catalog** - Published products are read from Supabase with a local fallback.
2. **Owner-only management** - Admin access requires a trusted `app_metadata.role = admin` claim and database RLS policies.
3. **Customer submissions** - Orders, messages, and pending reviews are stored in Supabase.
4. **Moderation** - Reviews require owner approval before appearing publicly.
5. **Public uploads restricted** - Only authenticated admins can upload product PNGs.

## How to Use

1. Complete the [Supabase setup](#supabase-setup), then deploy the static files over HTTPS.
2. Browse products and use the editor to customize products and designs.
3. Submit an order request, contact message, or moderated review through the storefront.
4. Sign in at `admin.html` with the owner account to manage store data.

## Development

This is a static HTML/CSS/JavaScript website with no build process required. Supabase access requires network connectivity and the SQL setup above.

## Support

For questions about this frontend implementation, check the code comments or contact the development team.
