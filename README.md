# 令和8年度 光工学プログラム 教員投票

Use a private deployment. GitHub Pages alone cannot run the Flask application.
The roster is visible to anyone with the site URL. Confirm permission before publishing.

## Railway
Deploy the repository as one service with one replica. Attach a volume at /data before starting.
Set ADMIN_PASSWORD to a unique random password and VOTER_CODES to a JSON object
mapping each evaluator name (without spaces) to a distinct long random string.
Example format only: {"山田太郎":"REPLACE_WITH_PERSONAL_SECRET"}
Use service variables only. Never commit credentials. Start with the Procfile command.
Check /health, then use the HTTPS domain at / for voting and /results.html for results
(username admin). Export the detail CSV after voting. Back up the volume separately.
Do not test with real names in the live database.

## Local
Install requirements with python -m pip install -r requirements.txt and set the same
variables in the environment. Run python app.py and open http://127.0.0.1:5058/.
Set VOTE_DIR to an existing private directory outside OneDrive for real votes.
A resubmission replaces the entire ballot. A dash is excluded from averages.
Use one browser profile per judge because the form saves drafts locally.
The program is based on the 2026-12-23 draft. Recheck program.json before opening voting.
