public with sharing class AccountController {
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts(Integer limitSize) {
        if (limitSize == null) {
            limitSize = 50;
        }
        // select a small set of useful fields for display
        return [
            SELECT Id, Name, Industry, Type, Phone, BillingCity
            FROM Account
            ORDER BY LastModifiedDate DESC
            LIMIT :limitSize
        ];
    }
}