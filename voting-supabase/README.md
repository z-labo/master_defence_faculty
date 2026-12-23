Deploy only docs/ to GitHub Pages. The root Flask app is independent.
Run setup.sql once on the new master-thesis-voting project. Check expected_38 = 38.
In Supabase Authentication add confirmed email/password users. Insert their UUIDs and unique display_name into r8_members. Add only the administrator UUID to r8_admins.
Use index.html for votes and results.html for admins. Local drafts are per account. Blank fields keep previously submitted scores. Select 評価しない to exclude.
Build from voting-supabase with npm ci then npx esbuild main.js --bundle --minify --outfile=../docs/app.js
Keep the repository private unless release of the roster and other files is authorized.
