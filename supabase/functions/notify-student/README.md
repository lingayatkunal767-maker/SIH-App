# Supabase Edge Function: `notify-student`

Dispatches real-time multi-channel alerts for the Ministry of Tribal Affairs (MoTA) Scholarship Mobile Application:
1. **FCM Push Notifications**: Sends system lock-screen push notifications to the student's phone even when the app is killed/closed.
2. **SMS Alerts**: Dispatches SMS alerts via Twilio (or Fast2SMS) for critical DBT payments.
3. **Email Alerts**: Sends official MoTA-branded HTML confirmation emails via Resend.
4. **Realtime In-App Sync**: Automatically logs the notification in Supabase `student_notifications` table to stream live to the Flutter UI.

---

## 1. Environment Secrets

Set these in your Supabase project dashboard (**Project Settings > Edge Functions > Secrets**) or via the Supabase CLI:

```bash
# Firebase Cloud Messaging (FCM)
supabase secrets set FCM_SERVER_KEY="your-firebase-cloud-messaging-server-key"

# Twilio SMS
supabase secrets set TWILIO_ACCOUNT_SID="ACXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
supabase secrets set TWILIO_AUTH_TOKEN="your_twilio_auth_token"
supabase secrets set TWILIO_PHONE_NUMBER="+1234567890"

# Resend Email
supabase secrets set RESEND_API_KEY="re_123456789"
supabase secrets set RESEND_FROM_EMAIL="scholarships@tribal.gov.in"
```

> **Note:** If any secret is omitted during testing/demo, the Edge Function operates in mock preview mode and returns simulated success without throwing runtime exceptions.

---

## 2. Deploy to Supabase

```bash
# Test locally
supabase functions serve notify-student --no-verify-jwt

# Deploy to Supabase Cloud
supabase functions deploy notify-student --no-verify-jwt
```

---

## 3. Test with cURL

```bash
curl -i --location --request POST 'https://kvkptkctpiubbtoixxpm.supabase.co/functions/v1/notify-student' \
  --header 'Authorization: Bearer YOUR_ANON_OR_SERVICE_KEY' \
  --header 'Content-Type: application/json' \
  --data '{
    "student_id": "dddddddd-dddd-dddd-dddd-dddddddddddd",
    "application_id": "MOTA-2024-08172",
    "type": "payment",
    "title": "Scholarship Disbursed: ₹20,000",
    "message": "Your scholarship payment of ₹20,000 has been credited to State Bank of India via DBT.",
    "amount": 20000,
    "utr_number": "UTR8849210041",
    "bank_name": "State Bank of India",
    "channel": "all"
  }'
```

---

## 4. Triggering Automatically via Supabase Database Webhook

You can automatically call this function whenever a new disbursement is updated to `'Success'` in your database:
1. Open Supabase Dashboard -> **Database** -> **Webhooks**.
2. Click **Create Webhook**.
3. Name: `on_disbursement_settled_notify`.
4. Table: `disbursements`.
5. Events: `INSERT`, `UPDATE`.
6. Webhook Type: **Supabase Edge Function** -> select `notify-student`.
