trigger EventTaskHealthCheckTrigger on Event_Task__c (after insert, after update, after delete) {
    
    If(Trigger.isAfter){
        EventTaskHealthCheckTriggerHandler handler= New EventTaskHealthCheckTriggerHandler();
        
        if(Trigger.isInsert){
            handler.handleAfterInsert(Trigger.new);// Passing all the Newly Created recordsa Inside the After Insert Function
        }
        
        else if(Trigger.isUpdate){
            handler.handleAfterUpdate(trigger.new, trigger.OldMap);//Passing all the Updated Records along with the Old records inside the After update function
        }
        
        else If(Trigger.isDelete){
            handler.handleAfterDelete(Trigger.old);// Passing all the Deleted Records inside the After Delete Function
        }
    }
    
    
}