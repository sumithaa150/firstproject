global with sharing class NightlyReviewScheduler
    implements Schedulable {

    global void execute(SchedulableContext sc) {

        // 1️⃣ Get all pending review jobs
        List<Case_Review_Job__c> pendingJobs = [
            SELECT Id, Account__c
            FROM Case_Review_Job__c
            WHERE Status__c = 'Pending'
        ];

        // 2️⃣ Launch one batch per Account
        for (Case_Review_Job__c job : pendingJobs) {

            Database.executeBatch(
                new CaseReviewBatch(job.Account__c),
                200
            );

            // Mark job as processed
            job.Status__c = 'Processed';
        }

        // 3️⃣ Update job status
        if (!pendingJobs.isEmpty()) {
            update pendingJobs;
        }
    }
}