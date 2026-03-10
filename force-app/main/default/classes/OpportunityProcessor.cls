public class OpportunityProcessor implements Queueable {
    // store id of opportunity record
    private Id opportunityId;
    public OpportunityProcessor(Id oppId) {
        this.opportunityId = oppId;
    }

    public void execute(QueueableContext context) {
        
        Opportunity opp = [SELECT Id, Name, Amount, StageName, CloseDate FROM Opportunity WHERE Id = :opportunityId LIMIT 1];

   
        Decimal calculatedAmount = opp.Amount * 1.1; 

        opp.Amount = calculatedAmount;
        update opp;


        System.debug('Opportunity ' + opp.Name + ' processed. New amount: ' + opp.Amount);
    }
}