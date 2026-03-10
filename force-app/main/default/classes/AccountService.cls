public with sharing class AccountService {
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts() {
        // Check CRUD permission first
        if (!Schema.sObjectType.Account.isAccessible()) {
            throw new AuraHandledException('You do not have permission to access Account records.');
        }

        // Query only accessible fields (FLS)
        List<Account> records = [
            SELECT Id, Name, AnnualRevenue
            FROM Account
            LIMIT 50
        ];

        // Optionally check field-level security before returning
        records = (List<Account>) Security.stripInaccessible(
            AccessType.READABLE,
            records
        ).getRecords();

        return records;
    }
}