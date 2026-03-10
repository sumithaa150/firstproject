trigger OpportunityTriggers on Opportunity (after insert) {

    for (Opportunity opp : Trigger.new) {
       
        System.enqueueJob(new OpportunityProcessor(opp.Id));
    }
}