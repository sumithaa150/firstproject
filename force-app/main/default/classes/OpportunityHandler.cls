public class OpportunityHandler {

    public static void handleHighValueOpportunities(List<Opportunity> oppList) {
        
        // new task and opportunity is created 
        
        List<Task> approvalRequestsToInsert = new List<Task>();
        
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        
// to check the amount not equal to null and also it should be greater than 100000 so that it pass:step 1

        for (Opportunity opp : oppList) {
            if (opp.Amount != null && opp.Amount > 100000) {

             // the task is created if the opportunity meets the above criteria:step 2
           
                Task approval = new Task(); // new task 
                approval.Subject = 'Approval Request: Amount exceeds threshold';
                approval.WhatId = opp.Id;
                approval.Status = 'Not Started';
                approval.Priority = 'High';
                approvalRequestsToInsert.add(approval);

                // to Update opportunity stage : step 3
                
                Opportunity updatedOpp = new Opportunity(
                    Id = opp.Id,
                    StageName = 'Pending Approval'
                );
                oppsToUpdate.add(updatedOpp);
            }
        }

        if (!approvalRequestsToInsert.isEmpty()) {
            insert approvalRequestsToInsert;
        }

        if (!oppsToUpdate.isEmpty()) {
            update oppsToUpdate;
        }
    }
}