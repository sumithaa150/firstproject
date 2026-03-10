global class OpportunityStaleBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {
    // Admin email to receive summary - change as appropriate
    private String adminEmail;
    
    // Constructor - allow passing admin email (useful for tests)
    public OpportunityStaleBatch() {
        this.adminEmail = 'admin@example.com';
    }
    public OpportunityStaleBatch(String adminEmail) {
        this.adminEmail = adminEmail;
    }

    // START: return a QueryLocator for Opportunities that are Closed-Won,
    // closed >= 365 days ago and not already marked stale.
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String soql = ''
            + 'SELECT Id, Name, StageName, CloseDate, Is_Stale__c '
            + 'FROM Opportunity '
            + 'WHERE StageName = \'Closed-Won\' '
            + 'AND CloseDate <= LAST_N_DAYS:365 '
            + 'AND (Is_Stale__c = FALSE OR Is_Stale__c = NULL)';
        return Database.getQueryLocator(soql);
    }

    // EXECUTE: for each scope of Opportunities, determine which have no Task/Event
    // in the last 6 months and mark them stale.
    global void execute(Database.BatchableContext bc, List<Opportunity> scope) {
        if (scope == null || scope.isEmpty()) {
            return;
        }
        // Collect opportunity Ids in this scope
        Set<Id> oppIds = new Set<Id>();
        for (Opportunity o : scope) oppIds.add(o.Id);

        // Compute cutoff for 6 months ago (use Date because many activity date fields are Date/DateTime)
        Date sixMonthsAgoDate = Date.today().addMonths(-6);
        Datetime sixMonthsAgoDateTime = Datetime.now().addMonths(-6);

        // Map to track which opportunities have recent activity
        Map<Id, Boolean> hasRecentActivity = new Map<Id, Boolean>();
        for (Id id : oppIds) hasRecentActivity.put(id, false);

        // Query Tasks related to these Opportunities that have relevant date fields within last 6 months
        List<Task> tasks = [
            SELECT Id, WhatId, ActivityDate, CreatedDate, LastModifiedDate
            FROM Task
            WHERE WhatId IN :oppIds
            AND (
                (ActivityDate != NULL AND ActivityDate >= :sixMonthsAgoDate)
                OR (CreatedDate >= :sixMonthsAgoDateTime)
                OR (LastModifiedDate >= :sixMonthsAgoDateTime)
            )
        ];

        for (Task t : tasks) {
            if (t.WhatId != null && hasRecentActivity.containsKey(t.WhatId)) {
                hasRecentActivity.put(t.WhatId, true);
            }
        }

        // Query Events related to these Opportunities that have StartDateTime (or Created/Modified) within last 6 months
        List<Event> events = [
            SELECT Id, WhatId, StartDateTime, CreatedDate, LastModifiedDate
            FROM Event
            WHERE WhatId IN :oppIds
            AND (
                (StartDateTime != NULL AND StartDateTime >= :sixMonthsAgoDateTime)
                OR (CreatedDate >= :sixMonthsAgoDateTime)
                OR (LastModifiedDate >= :sixMonthsAgoDateTime)
            )
        ];

        for (Event e : events) {
            if (e.WhatId != null && hasRecentActivity.containsKey(e.WhatId)) {
                hasRecentActivity.put(e.WhatId, true);
            }
        }

        // Build list of opportunities to update (those with no recent activity)
        List<Opportunity> toUpdate = new List<Opportunity>();
        for (Opportunity o : scope) {
            // if map says false (no recent activity) then mark stale
            if (hasRecentActivity.containsKey(o.Id) && !hasRecentActivity.get(o.Id)) {
                Opportunity u = new Opportunity(Id = o.Id, Is_Stale__c = true);
                toUpdate.add(u);
            }
        }

        // Update in bulk (with try/catch for safety)
        if (!toUpdate.isEmpty()) {
            try {
                update toUpdate;
            } catch (DmlException ex) {
                // In production consider logging to custom object or sending error email
                System.debug('Failed updating stale opportunities: ' + ex.getMessage());
            }
        }
    }

    // FINISH: send summary email to admin (counts)
    global void finish(Database.BatchableContext bc) {
        // We can build a brief summary using AsyncApexJob / query for the run,
        // but simplest is to query count of Is_Stale__c = TRUE that were recently set.
        // To keep this simple and reliable, we count all Opportunities marked stale today.
        Date today = Date.today();
        Integer countMarked = [SELECT count() FROM Opportunity WHERE Is_Stale__c = TRUE AND LastModifiedDate >= :Datetime.newInstance(today, Time.newInstance(0,0,0,0))];

        // Compose email
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { adminEmail });
        mail.setSubject('Opportunity Stale Batch - Summary');
        mail.setPlainTextBody('OpportunityStaleBatch finished. Opportunities marked stale today: ' + countMarked);
        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        } catch (Exception ex) {
            // In test contexts, email may be counted but not actually sent; catch any errors.
            System.debug('Error sending batch summary email: ' + ex.getMessage());
        }
    }
}