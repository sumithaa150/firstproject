public class EventRunningSheetController {
	@AuraEnabled(cacheable=true)
	public static Event_Plan__c getEventDetails(Id recordId){
		return[Select Event_Name__c, Event_Date__c from  Event_Plan__c where  Id=: recordId];
	}	

	@AuraEnabled(cacheable=true)
	public Static List<Event_Task__c> getTasks(Id recordId){
		return[Select Name, Task_Name__c, Due_Date__c, Assigned_To__c
		        From Event_Task__c
				where Event_Plan__c =: recordId Order By Due_Date__c];
	}
}