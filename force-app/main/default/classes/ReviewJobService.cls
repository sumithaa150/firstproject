public with sharing class ReviewJobService {

    @InvocableMethod(label='Enqueue Case Review Job')
    public static void enqueueReviewJob(List<Id> accountIds) {

        // Safety check
        if (accountIds == null || accountIds.isEmpty()) {
            return;
        }

        /* -------------------------------------------------------
         * STEP 1: Find Accounts that already have a Pending Job
         * -----------------------------------------------------*/
        Set<Id> accountsWithPendingJob = new Set<Id>();

        for (Case_Review_Job__c job : [
            SELECT Account__c
            FROM Case_Review_Job__c
            WHERE Account__c IN :accountIds
              AND Status__c = 'Pending'
        ]) {
            accountsWithPendingJob.add(job.Account__c);
        }

        /* -------------------------------------------------------
         * STEP 2: Prepare new Case_Review_Job__c records
         *         (ONLY for accounts without pending jobs)
         * -----------------------------------------------------*/
        List<Case_Review_Job__c> jobsToInsert = new List<Case_Review_Job__c>();

        // Start of current day (00:00:00)
        Datetime now = Datetime.now();
        Datetime startOfDay = Datetime.newInstance(
            now.date(),
            Time.newInstance(0, 0, 0, 0)
        );

        for (Id accId : accountIds) {
            if (!accountsWithPendingJob.contains(accId)) {
                Case_Review_Job__c job = new Case_Review_Job__c();
                job.Account__c = accId;
                job.Status__c = 'Pending';
                job.Requested_At__c = startOfDay;
                jobsToInsert.add(job);
            }
        }

        /* -------------------------------------------------------
         * STEP 3: Insert new jobs (NO upsert needed)
         * -----------------------------------------------------*/
        if (!jobsToInsert.isEmpty()) {
            insert jobsToInsert;
        }
    }
}