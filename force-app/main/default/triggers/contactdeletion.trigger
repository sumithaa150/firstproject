trigger contactdeletion on Contact (before delete) {
    Set<Id> contactIds = new Set<Id>();
    for (Contact c : Trigger.old) {
        contactIds.add(c.Id);
    }

    Map<Id, List<Opportunity>> contactOppsMap = new Map<Id, List<Opportunity>>();
    for (OpportunityContactRole ocr : [
        SELECT ContactId, Opportunity.Id, Opportunity.StageName
        FROM OpportunityContactRole
        WHERE ContactId IN :contactIds AND Opportunity.StageName NOT IN ('Closed Won', 'Closed Lost')
    ]) {
        if (!contactOppsMap.containsKey(ocr.ContactId)) {
            contactOppsMap.put(ocr.ContactId, new List<Opportunity>());
        }
        contactOppsMap.get(ocr.ContactId).add(ocr.Opportunity);
    }

    for (Contact c : Trigger.old) {
        if (contactOppsMap.containsKey(c.Id)) {
            c.addError('Cannot delete this Contact because it is associated with open Opportunities.');
        }
    }
}