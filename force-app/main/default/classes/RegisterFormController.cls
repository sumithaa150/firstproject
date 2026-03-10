public with sharing class RegisterFormController {

    @AuraEnabled
    public static Account createAccount(
        String firstName,
        String lastName,
        String phone,
        String country,
        String rating
    ) {

        Account acc = new Account();
        acc.Name = firstName + ' ' + lastName;
        acc.Phone = phone;
        acc.BillingCountry = country;
        acc.Rating = rating;

        insert acc;

        return [
    SELECT Id, API_Response__c
    FROM Account
    WHERE Id = :acc.Id
];
    }
}