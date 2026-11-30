
import os
import sys
import json
import base64
from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build
from email.mime.text import MIMEText

# If you modify these scopes, delete token.json.
SCOPES = ['https://www.googleapis.com/auth/gmail.readonly', 'https://www.googleapis.com/auth/gmail.send']

# Resolve paths relative to this script (src/tools/builtin/)
# project root is 4 levels up
ROOT_DIR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
TOKEN_PATH = os.path.join(ROOT_DIR, 'token.json')
CREDS_PATH = os.path.join(ROOT_DIR, 'credentials.json')

def get_service():
    creds = None
    if os.path.exists(TOKEN_PATH):
        creds = Credentials.from_authorized_user_file(TOKEN_PATH, SCOPES)
    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            creds.refresh(Request())
        else:
            if not os.path.exists(CREDS_PATH):
                raise Exception(f"credentials.json not found at: {CREDS_PATH}")
            flow = InstalledAppFlow.from_client_secrets_file(CREDS_PATH, SCOPES)
            creds = flow.run_local_server(port=0)
        with open(TOKEN_PATH, 'w') as token:
            token.write(creds.to_json())
    return build('gmail', 'v1', credentials=creds)

def list_messages(service, query=None, max_results=5):
    results = service.users().messages().list(userId='me', q=query, maxResults=max_results).execute()
    messages = results.get('messages', [])
    if not messages:
        return f"No messages found for: {query}" if query else "No messages found."

    summary = f"Results ({len(messages)} messages):\n"
    for msg in messages:
        m = service.users().messages().get(userId='me', id=msg['id'], format='full').execute()
        headers = m['payload']['headers']
        subject = next((h['value'] for h in headers if h['name'] == 'Subject'), "No subject")
        sender = next((h['value'] for h in headers if h['name'] == 'From'), "Unknown")
        summary += f"- ID: {msg['id']} | From: {sender} | Subject: {subject}\n"
    return summary

def get_message_content(service, msg_id):
    m = service.users().messages().get(userId='me', id=msg_id, format='full').execute()
    parts = m['payload'].get('parts', [])
    body = ""
    if not parts:
        body = m['payload']['body'].get('data', '')
    else:
        for part in parts:
            if part['mimeType'] == 'text/plain':
                body = part['body'].get('data', '')
                break
    if body:
        return base64.urlsafe_b64decode(body).decode()
    return "Empty content or unsupported format."

def send_message(service, to, subject, body):
    message = MIMEText(body)
    message['to'] = to
    message['from'] = 'me'
    message['subject'] = subject
    raw = base64.urlsafe_b64encode(message.as_bytes()).decode()
    res = service.users().messages().send(userId='me', body={'raw': raw}).execute()
    return f"Message sent (ID: {res['id']})"

def create_draft(service, to, subject, body):
    message = MIMEText(body)
    message['to'] = to
    message['from'] = 'me'
    message['subject'] = subject
    raw = base64.urlsafe_b64encode(message.as_bytes()).decode()
    res = service.users().drafts().create(userId='me', body={'message': {'raw': raw}}).execute()
    return f"Draft created (ID: {res['id']})"

if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(1)
    action = sys.argv[1]
    try:
        service = get_service()
        if action == 'list':
            q = sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] != "None" else None
            count = int(sys.argv[3]) if len(sys.argv) > 3 else 5
            print(list_messages(service, q, count))
        elif action == 'read': print(get_message_content(service, sys.argv[2]))
        elif action == 'send': print(send_message(service, sys.argv[2], sys.argv[3], sys.argv[4]))
        elif action == 'draft': print(create_draft(service, sys.argv[2], sys.argv[3], sys.argv[4]))
    except Exception as e:
        print(f"Error: {str(e)}")
