# Trendy Headaches (V2)

An iOS app that helps people living with chronic illnesses keep track of their symptoms and medications. Built with SwiftUI and Supabase.

This is a ground-up rebuild of [Trendy Headaches V1](https://github.com/abbiebarnhardt19/Trendy-Headaches-V1), restarted with an updated user interface and reorganized code.

> **Status: in active development.** Accounts, onboarding, profile management and history import are built. The Log, Table and Analytics tabs are placeholders.

## Why it exists

Chronic illness is hard to describe from memory. Trendy Headaches aims to give people a record of what they are experiencing and what they are taking for it, so they can spot patterns and bring better information to their doctors.

## What works today

- **Accounts:** sign-up with email confirmation, sign-in, password reset through deep links, and log out.
- **Guided setup:** choose symptoms, add medications and pick a color theme.
- **Medication management:** record dosage, type, frequency limits and dates, and link a medication to a symptom. Changing a dose can preserve the earlier one as history.
- **History import:** bring in past records from CSV, TSV, TXT or JSON files. The app detects dates and severity, rescales severity to a 1–10 scale, skips entries already saved and reports rejected ones.
- **Personalization:** color themes applied across the app.
- **Privacy:** an in-app data policy.

## Roadmap

- Daily symptom logging
- Table view of past logs
- Analytics and trend charts
- Complete account deletion, including logs and the sign-in record
- Automated tests

## Tech stack

| Area | Choice |
|---|---|
| Language | Swift |
| UI | SwiftUI |
| Backend | Supabase (authentication and database) |
| Dependencies | Swift Package Manager (`supabase-swift`) |

## Code organization

Inside `Restart Trendy Headaches/`:

- `Views/`: screens, grouped by flow (onboarding, password recovery, main tabs)
- `Components/`: reusable interface pieces and data models
- `Functions and Managers/`: Supabase access, file parsing, theming and screen logic

## Running it locally

1. Clone the repository and open `Restart Trendy Headaches.xcodeproj` in an Xcode version that supports iOS 26.2.
2. Create a Supabase project with `Users`, `Symptoms`, `Medications` and `Logs` tables. The database schema is not yet included in this repository.
3. Add a `.env` file to the app target:

   ```
   SUPABASE_URL=your-project-url
   SUPABASE_ANON_KEY=your-anon-key
   ```

4. Add `trendyheadaches://login-callback` and `trendyheadaches://reset-password` to the allowed redirect URLs in Supabase.
5. Build and run.

## Disclaimer

Trendy Headaches is a self-tracking tool. It does not provide medical advice, diagnosis or treatment.

## Author

Abigail Barnhardt
