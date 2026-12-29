# Campus Lab Loans

CSCI410 Project 2 (Version 2): Campus Lab Equipment & Maker-Space Loan System.

- `lib/`: the Flutter application
- `loan_api/app/`: the PHP API, hosted on Wasmer
- `loan_api/database.sql`: creates the MySQL tables

## Setup

1. Upload the `loan_api` folder to Wasmer with a MySQL database, and run `database.sql` once.
2. Deploy `loan_api/email_script.gs` on script.google.com as a web app, then add the environment variables `EMAIL_SCRIPT_URL` and `EMAIL_SECRET` on Wasmer (used to send the verification code).
3. Write the address of the API in `lib/api.dart`.
4. Create an account in the app, then make it an admin with this SQL:

```sql
UPDATE users SET role = 'admin' WHERE email = 'your email';
```

The admin can change a student account to an attendant account from the Attendants page.
