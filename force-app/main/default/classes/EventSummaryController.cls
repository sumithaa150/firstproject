public class EventSummaryController {
    //Step 1-- Apex Class EventSummaryController  
    //Step 2-- Retrive Summary of Total Task Count Grouped By Task Status(Not Started/In progresss/ Completed)--- NotStarted, 5
    
    public Static map<String, Integer> getTaskStatusSummary(Id eventPlanId){
        
        Map<String, Integer> taskStatusSummary = new Map<String, Integer>();
        for(AggregateResult result :[Select Task_Status__c, COUNT(Id) cnt from Event_Task__c 
                                     Where Event_Plan__c =: eventPlanId Group By Task_Status__c])
        {
            taskStatusSummary.put((String)result.get('Task_Status__c'),(Integer)result.get('cnt'));
        }
        
        return taskStatusSummary;
    }
    
    //Step 3-- Retrive Open Tasks Ordered By the Due Date in the Desc Order
    Public Static List<Event_Task__c> getOpenTasks(id eventPlanId){
        List<Event_Task__c> openTasks = new List<Event_Task__c>();
        opentasks=[Select Id, Name, Due_Date__c ,Task_Status__c From Event_Task__c
                   Where Event_Plan__c=: eventPlanId AND Task_Status__c='Not Started' Order By Due_Date__c DESC ];
        return openTasks;
    }
    
    // Step 4-- Retrive Summary of Expenses Aggregated By category
    Public Static Map<String,Decimal> getExpensesByCategory(Id eventPlanId){
        Map<String, Decimal> expenseByCategory = new Map<String, Decimal>();
        for(AggregateResult agg:[Select Category__c , SUM(Amount__c) total From Event_Expense__c
                                 where Associated_Event__c =:eventPlanId Group By Category__c])
        {
            expenseByCategory.PUT((String)agg.get('Category__c'), (Decimal)agg.get('total'));
            
        }
        return expenseByCategory;
    }
    
    //Step 5-- Retrive Most Expensive Expense on Event With Name and Amount
    Public Static Event_Expense__c getMostExpensiveExpense(Id eventPlanId){
        Event_Expense__c mostExpensiveExpense; //sObject Data
        List<Event_Expense__c> expenses=[Select Id, Name, Amount__c From Event_Expense__c
                                         where Associated_Event__c=: eventPlanId Order By Amount__C DESC Limit 1];
        
        if(!expenses.isEmpty()){
            mostExpensiveExpense= expenses[0];
        }
        return mostExpensiveExpense;
    }
    
}