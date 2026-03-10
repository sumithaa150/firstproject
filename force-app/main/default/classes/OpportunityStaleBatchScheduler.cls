global class OpportunityStaleBatchScheduler implements Schedulable {
    // Example: schedule daily at 2:00 AM using scheduler expression or UI scheduled job
    global void execute(SchedulableContext sc) {
        // choose an appropriate scope (e.g., 200). Adjust if you expect lots of records.
        Database.executeBatch(new OpportunityStaleBatch('admin@example.com'), 200);
    }
}