trigger SetLeadRating on Lead (before insert, before update) {
    for (Lead lead : Trigger.new) {
        if (lead.LeadSource == 'Web') {
            lead.Rating = 'Cold';
        } else {
            lead.Rating = 'Hot';
        }
    }
}