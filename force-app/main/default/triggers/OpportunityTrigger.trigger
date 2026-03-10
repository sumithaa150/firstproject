trigger OpportunityTrigger on Opportunity (after insert, after update) {
    OpportunityHandler.handleHighValueOpportunities(Trigger.new);
}