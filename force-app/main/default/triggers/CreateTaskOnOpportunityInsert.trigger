trigger CreateTaskOnOpportunityInsert on Opportunity (after insert) {
    List<Task> tasksToInsert = new List<Task>();

    for (Opportunity opp : Trigger.new) {
        Task followUp = new Task(
            Subject = 'Follow up task on Opportunity',
            WhatId = opp.Id,
            Status = 'Not Started',
            Priority = 'Normal'
        );
        tasksToInsert.add(followUp);
    }

    if (!tasksToInsert.isEmpty()) {
        insert tasksToInsert;
    }
}