public with sharing class ContactTriggerHandler {
    // Called from before insert and before update
    public static void handleBeforeInsertOrUpdate(List<Contact> newContacts) {
        if (newContacts == null || newContacts.isEmpty()) return;

        Set<Id> accountIds = new Set<Id>();
        for (Contact c : newContacts) {
            if (c.AccountId != null && c.Email != null) {
                // case-insensitive check for domain
                String emailLower = c.Email.trim().toLowerCase();
                if (emailLower.endsWith('@example.com')) {
                    accountIds.add(c.AccountId);
                }
            }
        }

        if (accountIds.isEmpty()) return;

        // Query all accounts in one SOQL
        Map<Id, Account> accounts = new Map<Id, Account>(
            [SELECT Id, Is_Internal_Partner__c FROM Account WHERE Id IN :accountIds]
        );

        List<Account> accountsToUpdate = new List<Account>();
        for (Id acctId : accountIds) {
            Account a = accounts.get(acctId);
            if (a == null) {
                // If Account record is not found (shouldn't normally happen), skip
                continue;
            }
            // Only change when not already true to avoid unnecessary DML
            if (a.Is_Internal_Partner__c == null || a.Is_Internal_Partner__c == false) {
                a.Is_Internal_Partner__c = true;
                accountsToUpdate.add(a);
            }
        }

        if (!accountsToUpdate.isEmpty()) {
            // Single DML outside any loops
            update accountsToUpdate;
        }
    }

    // Called from before delete
    public static void handleBeforeDelete(List<Contact> deletingContacts) {
        if (deletingContacts == null || deletingContacts.isEmpty()) return;

        // Collect accountIds for contacts that are primary and have an Account
        Set<Id> acctIdsToCheck = new Set<Id>();
        Set<Id> deletingContactIds = new Set<Id>();
        for (Contact c : deletingContacts) {
            if (c.Is_Primary__c == true && c.AccountId != null) {
                acctIdsToCheck.add(c.AccountId);
                deletingContactIds.add(c.Id);
            }
        }

        if (acctIdsToCheck.isEmpty()) return;

        // Query remaining primary contacts for these accounts, excluding those being deleted.
        List<Contact> remainingPrimaries = [
            SELECT Id, AccountId
            FROM Contact
            WHERE AccountId IN :acctIdsToCheck
              AND Is_Primary__c = true
              AND Id NOT IN :deletingContactIds
        ];

        // Map accountId -> count of remaining primary contacts
        Map<Id, Integer> remainingPrimaryCountByAccount = new Map<Id, Integer>();
        for (Contact c : remainingPrimaries) {
            Integer count = remainingPrimaryCountByAccount.get(c.AccountId);
            remainingPrimaryCountByAccount.put(c.AccountId, (count == null ? 1 : count + 1));
        }

        // For each contact being deleted that is primary, if account will have 0 remaining primaries, block delete
        for (Contact c : deletingContacts) {
            if (c.Is_Primary__c == true && c.AccountId != null) {
                Integer others = remainingPrimaryCountByAccount.get(c.AccountId);
                if (others == null || others == 0) {
                    c.addError('Cannot delete this Contact because it is the only primary Contact for the parent Account.');
                }
            }
        }
    }
}