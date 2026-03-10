public with sharing class AccountSearchController {
    @AuraEnabled(cacheable=true)
    public static List<Account> searchAccounts(String searchKey) {
        // Avoid null issues
        if(String.isBlank(searchKey)) {
            return [SELECT Id, Name, Phone, Website FROM Account LIMIT 50];
        }
        return [
            SELECT Id, Name, Phone, Website 
            FROM Account 
            WHERE Name LIKE :('%' + searchKey + '%') 
            LIMIT 50
        ];
    }
}