const stringsEn = <String, String>{
  // App & onboarding
  'app_name': 'Hoshiyar',
  'tagline': 'Check before you trust',
  'onboard_title': 'Your personal scam checker',
  'onboard_sub':
      'Check messages, links, emails and calls in seconds. Hoshiyar explains every red flag in your language.',
  'choose_language': 'Choose your language',
  'privacy_promise': 'Your messages never leave your phone',
  'privacy_promise_sub':
      'All checks run offline on your device. No account, no server.',
  'get_started': 'Get started',
  'continue': 'Continue',
  'cancel': 'Cancel',
  'save': 'Save',
  'remove': 'Remove',
  'delete': 'Delete',
  'next': 'Next',
  'done': 'Done',

  // Navigation
  'nav_home': 'Home',
  'nav_history': 'History',
  'nav_learn': 'Learn',
  'nav_settings': 'Settings',

  // Home
  'home_greeting': 'Stay alert, stay safe',
  'home_hero_title': 'Got a suspicious message?',
  'home_hero_sub':
      'Paste it or share it to Hoshiyar from WhatsApp, SMS or Gmail.',
  'paste_check': 'Paste & check',
  'clipboard_empty': 'Clipboard is empty. Copy a message first.',
  'or_choose': 'What do you want to check?',
  'type_message': 'Message',
  'type_message_sub': 'SMS, WhatsApp',
  'type_link': 'Link',
  'type_link_sub': 'Website, QR link',
  'type_email': 'Email',
  'type_email_sub': 'Sender & content',
  'type_call': 'Call',
  'type_call_sub': 'Number & what they said',
  'recent': 'Recent checks',
  'see_all': 'See all',
  'no_history': 'No checks yet. Your results will appear here.',
  'offline_badge': 'Offline',
  'tip_title': 'Tip of the day',
  'tip1':
      'Banks and wallets never ask for your OTP, PIN or password. Not on call, not on SMS.',
  'tip2':
      'A "new number" from a relative asking for money? Call their old number first.',
  'tip3': 'Real prizes never ask you to pay a fee first.',
  'tip4': 'Look closely at links: easypaisa-verify.xyz is not Easypaisa.',
  'tip5': 'Never install AnyDesk or TeamViewer because a caller asked you to.',
  'tip6':
      'Someone "sent money by mistake"? Check your real balance in the official app.',
  'tip7': 'Government aid like BISP is never released after you pay a fee.',
  'tip8': 'Pressure and urgency are the scammer\'s main tools. Take a minute.',
  'stats_checked': 'Checked',
  'stats_scams': 'Scams caught',

  // Check screens
  'check_message_title': 'Check a message',
  'check_link_title': 'Check a link',
  'check_email_title': 'Check an email',
  'check_call_title': 'Check a call',
  'check_message_help': 'Paste the full SMS or WhatsApp message.',
  'check_link_help': 'Paste the website address. Don\'t open it yet.',
  'check_email_help':
      'Add the sender address and paste the email. Full headers give better results.',
  'check_call_help':
      'Enter the caller\'s number and what they asked you to do.',
  'hint_message': 'e.g. Mubarak ho! Aap ka inaam nikla hai…',
  'hint_sender': 'Sender number or name (optional)',
  'hint_link': 'https://…',
  'hint_email_from': 'From, e.g. HBL <support@hbl-alerts.com>',
  'hint_email_reply': 'Reply-To (optional)',
  'hint_email_subject': 'Subject',
  'hint_email_body': 'Paste the email text here',
  'hint_call_number': 'Caller number, e.g. 0300 1234567',
  'hint_call_script': 'What did the caller say or ask? (optional)',
  'label_sender': 'Sender',
  'label_text': 'Message',
  'paste': 'Paste',
  'clear': 'Clear',
  'check_now': 'Check now',
  'empty_input': 'Please enter something to check.',
  'auto_detected': 'Detected as {x}',
  'call_screen_note':
      'Tip: right after a suspicious call, open Hoshiyar and type what the caller said.',

  // Result
  'verdict_safe': 'Looks safe',
  'verdict_suspicious': 'Be careful',
  'verdict_scam': 'Likely scam',
  'verdict_safe_sub': 'We found no common scam signs. Stay alert anyway.',
  'verdict_suspicious_sub': 'Some warning signs found. Verify before you act.',
  'verdict_scam_sub':
      'Strong scam signs found. Do not reply, pay or share anything.',
  'risk_score': 'Risk score',
  'red_flags': 'Red flags',
  'good_signs': 'Good signs',
  'notes': 'Note',
  'no_red_flags': 'No red flags found.',
  'what_to_do': 'What you should do',
  'your_text': 'Checked text',
  'share_warning': 'Warn family',
  'listen': 'Listen',
  'stop': 'Stop',
  'report': 'Report',
  'check_another': 'Check another',
  'copy_result': 'Copy result',
  'copied': 'Copied',
  'report_title': 'Report this scam',
  'report_pta_sms': 'Report to PTA by SMS (9000)',
  'report_pta_call': 'Call PTA helpline (0800-55055)',
  'report_nccia_call': 'Call NCCIA cybercrime (1799)',
  'report_nccia_web': 'File complaint at NCCIA website',
  'call_helpline': 'Call {x} official helpline ({y})',
  'disclaimer':
      'Hoshiyar gives an estimate, not a guarantee. When in doubt, contact the company through its official number.',

  // AI
  'ai_check': 'AI deep check',
  'ai_checking': 'AI is analyzing…',
  'ai_result': 'AI opinion',
  'ai_need_key':
      'Add your free Gemini API key in Settings to use AI deep check.',
  'ai_error': 'AI check failed: {x}',
  'ai_privacy_title': 'Send to AI?',
  'ai_privacy_body':
      'For the AI deep check, this text is sent to Google Gemini using your own API key. The offline check never sends anything. Remove names or numbers you don\'t want to share.',
  'ai_offline_first': 'Offline check done. Want a second opinion from AI?',

  // Warning card
  'warning_card_title': 'SCAM ALERT',
  'warning_card_body':
      'I received this message. It is a scam. Do not reply, pay, or share any code.',
  'warning_card_footer': 'Checked with Hoshiyar, the free scam checker',
  'share_text':
      '⚠️ Scam alert! I received this message and Hoshiyar marked it as "{x}" ({y}/100). Don\'t reply, pay or share any code:\n\n"{z}"',

  // History
  'history_title': 'History',
  'clear_history': 'Clear history',
  'clear_history_confirm': 'Delete all saved checks from this phone?',
  'history_saved_local': 'Saved only on this phone',

  // Learn
  'learn_title': 'Learn',
  'quiz_title': 'Scam or safe?',
  'quiz_sub': 'Test yourself with real-style messages',
  'quiz_start': 'Start quiz',
  'is_scam_btn': 'Scam',
  'is_safe_btn': 'Safe',
  'correct': 'Correct!',
  'wrong': 'Not quite',
  'quiz_score': 'You got {x} of {y} right',
  'quiz_again': 'Play again',
  'why': 'Why',
  'question_of': 'Question {x} of {y}',
  'scam_types_title': 'Common scams in Pakistan',
  'st_prize': 'Fake prize & lucky draw',
  'st_prize_d':
      'You "won" Jeeto Pakistan or a lucky draw, but must pay a fee first.',
  'st_bank': 'Fake bank & wallet alerts',
  'st_bank_d':
      'Your account or SIM will be blocked unless you share your OTP or update your CNIC.',
  'st_bisp': 'Fake BISP / Ehsaas payments',
  'st_bisp_d':
      'Real BISP messages come only from 8171 and never ask for a fee.',
  'st_relative': 'Relative in trouble',
  'st_relative_d':
      'A "new number" from a family member who urgently needs money.',
  'st_job': 'Online job & task scams',
  'st_job_d': 'Earn daily by liking videos, after paying a registration fee.',
  'st_wrong': '"Sent by mistake"',
  'st_wrong_d':
      'A fake credit SMS followed by a request to send the money back.',
  'st_courier': 'Courier & customs fees',
  'st_courier_d': 'Your parcel is stuck. Pay a small fee through a link.',
  'st_whatsapp': 'WhatsApp code theft',
  'st_whatsapp_d':
      'Someone asks for the 6-digit code you "received by mistake". It takes over your WhatsApp.',

  // Settings
  'settings_title': 'Settings',
  'language': 'Language',
  'simple_mode': 'Simple mode',
  'simple_mode_sub': 'Bigger text and fewer options, ideal for parents',
  'theme': 'Appearance',
  'theme_system': 'System',
  'theme_light': 'Light',
  'theme_dark': 'Dark',
  'ai_settings': 'AI deep check',
  'ai_key': 'Gemini API key',
  'ai_key_hint': 'Paste your key',
  'ai_key_saved': 'Key saved securely on this phone',
  'ai_key_none': 'Not set. The offline check still works.',
  'ai_key_help': 'Get a free key at aistudio.google.com',
  'ai_model': 'Model',
  'privacy_title': 'Privacy',
  'privacy_body':
      'Hoshiyar has no servers and no accounts. Checks run on your phone. History is stored only on this device. Only the optional AI deep check sends text to Google, with your own key.',
  'about': 'About',
  'version': 'Version {x}',
  'saved': 'Saved',

  // Findings: title + description
  'f_otp': 'Asks for your OTP or code',
  'f_otp_d': 'No bank, wallet or company ever asks for your one-time code.',
  'f_pin': 'Asks for PIN, password or card details',
  'f_pin_d': 'Anyone with these can empty your account.',
  'f_wa_hijack': 'WhatsApp code trick',
  'f_wa_hijack_d':
      'Sharing a 6-digit code lets someone take over your WhatsApp.',
  'f_prize': 'Prize or lottery claim',
  'f_prize_d': 'You can\'t win a draw you never entered.',
  'f_urgency': 'Creates urgency',
  'f_urgency_d': 'Scammers rush you so you don\'t stop to think.',
  'f_block': 'Threatens to block your account or SIM',
  'f_block_d': 'Fear of losing access is used to make you act fast.',
  'f_payment': 'Asks you to send money or pay a fee',
  'f_payment_d': 'Real prizes, jobs and aid don\'t need upfront payments.',
  'f_govt': 'Mentions a government scheme',
  'f_govt_d':
      'BISP, Ehsaas and PM schemes are often faked. Real BISP SMS come from 8171.',
  'f_job': 'Easy money or online job offer',
  'f_job_d': 'Task and like-videos jobs usually end with you paying them.',
  'f_relative': 'Family emergency or "new number"',
  'f_relative_d':
      'Call the person on their old number before sending anything.',
  'f_courier': 'Parcel or delivery problem',
  'f_courier_d': 'Fake courier messages lead to payment or data theft pages.',
  'f_authority': 'Police, FIA or legal threat',
  'f_authority_d':
      'Officials don\'t settle cases over WhatsApp or ask for payments.',
  'f_remote': 'Asks you to install an app or share screen',
  'f_remote_d':
      'Remote access apps let scammers control your phone and banking.',
  'f_crypto': 'Investment or crypto profit promise',
  'f_crypto_d': 'Guaranteed or very high returns are a classic fraud sign.',
  'f_wrong_transfer': '"Money sent by mistake"',
  'f_wrong_transfer_d':
      'Usually a fake credit SMS. Check your real balance in the official app.',
  'f_kyc': 'Asks to verify or update your details',
  'f_kyc_d':
      'Account updates are done in the official app or branch, not via message links.',
  'f_personal': 'Asks for personal information',
  'f_personal_d':
      'CNIC, date of birth or account numbers can be used for fraud.',
  'f_bait': 'Free gift or reward bait',
  'f_bait_d': 'Offers that seem too good are used as bait.',
  'f_safety': 'Contains a "don\'t share" warning',
  'f_safety_d': 'Genuine companies remind you not to share codes.',
  'f_otp_delivery': 'Looks like a normal code delivery',
  'f_otp_delivery_d':
      'It gives you a code instead of asking for one. Still, never share it.',
  'f_brand': 'Mentions {x}',
  'f_brand_d': 'Scammers often pretend to be well-known companies.',
  'f_impersonation': 'May be pretending to be {x}',
  'f_impersonation_d':
      'The message uses the {x} name together with risky requests.',
  'f_combo': 'Many scam signs together',
  'f_combo_d':
      'Several different tricks in one message is a strong scam signal.',
  'f_official_sender': 'Sent from {x}\'s official sender',
  'f_official_sender_d':
      'Sender names can sometimes be spoofed, so still don\'t share codes.',
  'f_fake_sender': 'Claims to be {x} but sent from a personal number',
  'f_fake_sender_d':
      'Companies send alerts from short codes or names, not 03xx numbers.',
  'f_has_link': 'Contains a link ({x})',
  'f_has_link_d': 'Don\'t open links in unexpected messages.',
  'f_link_short': 'Shortened link ({x})',
  'f_link_short_d': 'Short links hide the real destination.',
  'f_link_ip': 'Link uses a raw IP address',
  'f_link_ip_d': 'Real companies use proper domain names.',
  'f_link_tld': 'Unusual website ending ({x})',
  'f_link_tld_d': 'Cheap domain endings are popular with scam sites.',
  'f_link_http': 'Not a secure (https) link',
  'f_link_http_d': 'Never enter details on non-secure pages.',
  'f_link_puny': 'Link uses look-alike characters',
  'f_link_puny_d': 'Foreign letters can make a fake site look real.',
  'f_link_lookalike': 'Fake {x} website',
  'f_link_lookalike_d':
      'This address imitates {x} but is not its official website.',
  'f_link_subdomains': 'Very long, layered web address',
  'f_link_subdomains_d': 'Extra parts are used to hide the real site.',
  'f_link_at': 'Link contains a hidden "@" trick',
  'f_link_at_d': 'Everything before @ is ignored by the browser.',
  'f_link_keywords': 'Link uses bait words like "verify" or "claim"',
  'f_link_keywords_d': 'Phishing pages use these words to look official.',
  'f_link_long': 'Unusually long link',
  'f_link_long_d': 'Long links can hide tracking or the real destination.',
  'f_link_official': 'Official {x} website',
  'f_link_official_d': 'This domain belongs to {x}.',
  'f_email_freemail': 'Claims to be {x} but uses a free email',
  'f_email_freemail_d':
      'Companies don\'t send official mail from Gmail or Yahoo.',
  'f_email_lookalike': 'Look-alike sender domain: {x}',
  'f_email_lookalike_d': 'The sender address imitates a real company.',
  'f_email_name_mismatch': 'Sender name and address don\'t match ({x})',
  'f_email_name_mismatch_d':
      'The display name can be anything. The address is what counts.',
  'f_email_replyto': 'Replies go to a different address ({x})',
  'f_email_replyto_d': 'Your reply would reach someone else.',
  'f_email_attachment': 'Mentions a risky attachment type',
  'f_email_attachment_d':
      'Files like .apk, .exe, .html or .zip can contain malware.',
  'f_email_generic': 'Generic greeting like "Dear customer"',
  'f_email_generic_d': 'Real companies usually use your name.',
  'f_email_auth_fail': 'Email failed sender verification (SPF/DKIM/DMARC)',
  'f_email_auth_fail_d':
      'The email headers show it was not sent by the claimed domain.',
  'f_email_official': 'Sent from {x}\'s real domain',
  'f_email_official_d': 'The sender domain belongs to {x}.',
  'f_call_international': 'International number',
  'f_call_international_d': 'Unexpected foreign calls are often scams.',
  'f_call_wangiri': 'High-risk country code ({x})',
  'f_call_wangiri_d':
      'Missed calls from these codes try to make you call back at premium rates. Don\'t call back.',
  'f_call_mobile_official':
      'Claims to be official but calls from a mobile number',
  'f_call_mobile_official_d':
      'Banks and government offices don\'t call from personal 03xx numbers.',
  'f_call_official': 'Matches {x}\'s official helpline',
  'f_call_official_d': 'The number looks official.',
  'f_call_spoof_note': 'Numbers can be faked',
  'f_call_spoof_note_d':
      'Even an official-looking number can be spoofed. Hang up and call back yourself.',
  'f_call_hidden': 'Hidden or unknown caller',
  'f_call_hidden_d': 'Be careful with callers who hide their number.',
  'f_call_invalid': 'Unusual number format',
  'f_call_invalid_d': 'This doesn\'t look like a normal phone number.',

  // Advice
  'a_safe':
      'No action needed. If anything feels off, verify with the company directly.',
  'a_suspicious':
      'Don\'t act yet. Verify through the official app, website or helpline.',
  'a_otp': 'Never share your OTP, PIN, password or CNIC details with anyone.',
  'a_link': 'Don\'t open the link. Type the official website yourself instead.',
  'a_pay': 'Don\'t send any money or "fee".',
  'a_relative':
      'Call your relative on their old number or ask a question only they know.',
  'a_remote':
      'Don\'t install any app they suggest. Uninstall AnyDesk or TeamViewer if already installed.',
  'a_job': 'Real jobs never ask you to pay. Ignore and block.',
  'a_wrong_transfer':
      'Check your balance in the official app. Don\'t send money back to the caller.',
  'a_email':
      'Don\'t download attachments or reply. Report it as phishing in your email app.',
  'a_call':
      'Hang up. Call the company back on the number printed on your card or their website.',
  'a_brand': 'Contact {x} only through their official app or website.',
  'a_brand_helpline': 'If unsure, call {x} yourself on {y}.',
  'a_block': 'Block the sender and delete the message.',
  'a_report': 'Report it: forward the SMS to 9000 (PTA) or call 1799 (NCCIA).',
};
