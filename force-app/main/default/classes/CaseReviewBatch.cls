public with sharing class CaseReviewBatch
    implements Database.Batchable<SObject>, Database.Stateful {

    private Id accountId;
    private Integer totalFlagged = 0;

    public CaseReviewBatch(Id accId) {
        this.accountId = accId;
    }

    // ------------------------------------------------
    // START
    // ------------------------------------------------
    public Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator([
            SELECT Id
            FROM Case
            WHERE AccountId = :accountId
              AND Status != 'Closed'
        ]);
    }

    // ------------------------------------------------
    // EXECUTE
    // ------------------------------------------------
    public void execute(Database.BatchableContext bc, List<Case> scope) {

        Set<Id> caseIds = new Set<Id>();
        for (Case c : scope) {
            caseIds.add(c.Id);
        }

        // Get activities in last 30 days
        Set<Id> casesWithRecentActivity = new Set<Id>();

        for (Task t : [
            SELECT WhatId
            FROM Task
            WHERE WhatId IN :caseIds
              AND ActivityDate >= :System.today().addDays(-30)
        ]) {
            casesWithRecentActivity.add(t.WhatId);
        }

        for (Event e : [
            SELECT WhatId
            FROM Event
            WHERE WhatId IN :caseIds
              AND ActivityDate >= :System.today().addDays(-30)
        ]) {
            casesWithRecentActivity.add(e.WhatId);
        }

        // Flag cases with NO activity
        List<Case> casesToUpdate = new List<Case>();

        for (Case c : scope) {
            if (!casesWithRecentActivity.contains(c.Id)) {
                c.At_Risk__c = true;
                casesToUpdate.add(c);
                totalFlagged++;
            }
        }

        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
    }

    // ------------------------------------------------
    // FINISH
    // ------------------------------------------------
    public void finish(Database.BatchableContext bc) {

        Account acc = [
            SELECT Owner.Email
            FROM Account
            WHERE Id = :accountId
            LIMIT 1
        ];

        if (acc.Owner.Email != null) {
            Messaging.SingleEmailMessage email =
                new Messaging.SingleEmailMessage();

            email.setToAddresses(new String[] { acc.Owner.Email });
            email.setSubject('Case Review Batch Completed');
            email.setPlainTextBody(
                'Total cases marked At Risk: ' + totalFlagged
            );

            Messaging.sendEmail(
                new Messaging.SingleEmailMessage[] { email }
            );
        }
    }
}