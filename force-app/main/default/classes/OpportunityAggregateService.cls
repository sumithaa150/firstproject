public with sharing class OpportunityAggregateService {
    // Returns map of AccountId -> total Closed-Lost Amount (past 365 days)
    @InvocableMethod(label='Get Closed-Lost Amount for Accounts' description='Returns the total closed-lost amount for accounts in the past 365 days.')
    public static List<AggregateResultWrapper> getClosedLostAmount(List<IdWrapper> accounts) {
        Set<Id> acctIds = new Set<Id>();
        for (IdWrapper w : accounts) acctIds.add(w.accountId);

        // Aggregate query
        List<AggregateResult> aggs = [
            SELECT AccountId acc, SUM(Amount) total
            FROM Opportunity
            WHERE AccountId IN :acctIds
              AND StageName = 'Closed - Lost'
              AND CloseDate >= :Date.today().addDays(-365)
            GROUP BY AccountId
        ];

        Map<Id, Decimal> mapRes = new Map<Id, Decimal>();
        for (AggregateResult ar : aggs) {
            mapRes.put((Id)ar.get('acc'), (Decimal)ar.get('total'));
        }

        List<AggregateResultWrapper> out = new List<AggregateResultWrapper>();
        for (Id id : acctIds) {
            out.add(new AggregateResultWrapper(id, mapRes.containsKey(id) ? mapRes.get(id) : 0));
        }
        return out;
    }

    public class IdWrapper {
        @InvocableVariable(required=true) public Id accountId;
    }

    public class AggregateResultWrapper {
        @InvocableVariable public Id accountId;
        @InvocableVariable public Decimal totalAmount;
        public AggregateResultWrapper(Id a, Decimal t) { accountId=a; totalAmount=t; }
    }
}