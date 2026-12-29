// This code runs on script.google.com, not on Wasmer.
// It sends the verification code from your Gmail account.

// write the same word in the EMAIL_SECRET variable on Wasmer.
// Only change it on script.google.com, so the real word is not on GitHub
const SECRET = 'CHANGE-ME';

// called when our PHP page sends a request
function doPost(e) {
  try {
    const data = JSON.parse(e.postData.contents);
    if (SECRET === 'CHANGE-ME' || data.secret !== SECRET) {
      return ContentService.createTextOutput('wrong secret');
    }
    MailApp.sendEmail(data.to, data.subject, data.text, {name: 'Campus Lab Loans'});
    return ContentService.createTextOutput('sent');
  } catch (error) {
    return ContentService.createTextOutput('error: ' + error);
  }
}

// run this function once from the editor, to allow the script to send emails.
// You will receive a test email
function testEmail() {
  MailApp.sendEmail(Session.getEffectiveUser().getEmail(), 'Test', 'The script works');
}
