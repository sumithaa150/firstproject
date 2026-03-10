public with sharing class RegistrationController {

    @AuraEnabled
    public static void createContact(
        String firstName,
        String lastName,
        String email,
        String phone,
        String country) {
        Contact con = new Contact();
        con.FirstName = firstName;
        con.LastName = lastName;
        con.Email = email;
        con.Phone = phone;
        con.MailingCountry = country;
        insert con;
    }
}