# cPanel Deployment Guide — E-Cell DAV Jalandhar

## 1. Database Migration (phpMyAdmin)
1. In **cPanel → MySQL Databases**, create a database (e.g. `cpaneluser_ecell_dav`) and a DB user with **All Privileges**.
2. Open **cPanel → phpMyAdmin**, select that database in the left sidebar.
3. Click **Import**, upload `database/cpanel_migration.sql`, and click **Go**.
   - The file is **idempotent**: safe to run on both fresh and existing databases.
   - Verify the final result table reports: `admins=1`, `events=4`, `team_members=9`, `gallery=6`, `achievements=3`, `resources=5`, `site_settings=11`, `homepage_stats=4`, `social_links=4`.
   - All seeded images already point to Cloudinary (`ecell/seed/*`).
4. **Change the default admin password** (`ecelldavjalandhar@gmail.com` / `ecell@123`) before going live in production by generating a bcrypt hash with `php -r "echo password_hash('YOUR_STRONG_PASSWORD', PASSWORD_BCRYPT);"` and updating `admins.password_hash`.

## 2. Backend Upload (`public_html/backend`)
1. Upload the `backend/` folder to `public_html/backend/` (or an API subdomain).
2. Create `public_html/backend/.env` with your production values (**never commit or expose**):
   ```ini
   DB_HOST=localhost
   DB_PORT=3306
   DB_NAME=cpaneluser_ecell_dav
   DB_USER=cpaneluser_dbuser
   DB_PASS=your_db_password
   JWT_SECRET=generate_a_64_char_random_secret
   CLOUDINARY_URL=cloudinary://<api_key>:<api_secret>@<cloud_name>
   CLOUDINARY_FOLDER=ecell/uploads
   ```
   *(Do **not** include `<` or `>` brackets in `CLOUDINARY_URL`, and remove the Windows-only `CLOUDINARY_CA_BUNDLE` line on Linux cPanel.)*
3. Confirm `backend/.htaccess` is uploaded — it blocks direct HTTP access to `.env`, `.sql`, and `config/*` and forwards the `Authorization` header to PHP.
4. Verify `https://yourdomain.com/backend/.env` returns **`403`** and `https://yourdomain.com/backend/index.php` returns `{"success":true,...,"database_connected":true}`.
5. In **cPanel → Select PHP Version** (PHP 8.1–8.3), ensure `curl`, `pdo_mysql`, `fileinfo`, `openssl`, `mbstring` are enabled, and set `upload_max_filesize = 10M` and `post_max_size = 12M`.

## 3. Frontend Build & Upload (`public_html/`)
1. Set `VITE_API_URL=https://yourdomain.com/backend` in `frontend/.env.production` (or `.env.local` before building).
2. Run `cd frontend && npm run build`.
3. Upload the **contents** of `frontend/dist/` directly into `public_html/` (this includes `.htaccess` for SPA deep-link routing).

## 4. Pre-Launch Security Checklist
- [ ] Add your production domain to `allowedOrigins` in `backend/config/cors.php` and stop combining `Access-Control-Allow-Origin: *` with `Access-Control-Allow-Credentials: true`.
- [ ] Remove the hardcoded fallback JWT secret in `backend/config/jwt_helper.php` and the offline `admin/admin123` fallback in `backend/auth/login.php`.
- [ ] Enable **Force HTTPS Redirect** in cPanel (AutoSSL).
