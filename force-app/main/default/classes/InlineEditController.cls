public with sharing class InlineEditController {
    @AuraEnabled
    public static List<Account> updateAccounts(List<Account> updates) {
        if (updates == null || updates.isEmpty()) return new List<Account>();
        try {
            
            update updates;
            return updates;
        } catch (DmlException e) {
            
            throw new AuraHandledException('Unable to save records: ' + e.getMessage());
        }
    }
}