public with sharing class AccountHandler {

    /*public static void processAfterInsert(List<Account> newList) {

        List<Id> hotAccountIds = new List<Id>();

        for (Account acc : newList) {
            if (acc.Rating == 'Hot') {
                hotAccountIds.add(acc.Id);
            }
        }

        if (!hotAccountIds.isEmpty()) {
            updateApiResponseAsync(hotAccountIds);
        }
    }

    @future(callout=true)
    public static void updateApiResponseAsync(List<Id> accountIds) {

        String formatted = ApiCalloutExample.callAndFormat();

        List<Account> accountsToUpdate = new List<Account>();

        for (Id accId : accountIds) {
            accountsToUpdate.add(
                new Account(
                    Id = accId,
                    API_Response__c = formatted
                )
            );
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

*/
}