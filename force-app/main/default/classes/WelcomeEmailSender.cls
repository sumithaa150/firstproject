public class WelcomeEmailSender {
   //future method 
    @future (callout=true)
    // the id of contact id
    
    public static void sendWelcomeEmail(Id contactId) {
        //fetch the details of contact records based on Id
        
        Contact newContact = [SELECT Id, Email, FirstName, LastName FROM Contact WHERE Id = :contactId LIMIT 1];
        
        // to check if the contact has email address
        
        if (newContact.Email != null) {
            // contents of welcome email:
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { newContact.Email });
            mail.setSubject('Welcome to Our Service!');
            mail.setPlainTextBody('Hello ' + newContact.FirstName + ',\n\nWelcome to our service. We are glad to have you onboard!');

            // to send email:
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
}