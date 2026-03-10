trigger UpdateAccountPhoneNumber on Contact (after update) {
   
    Set<Id> accountIds = new Set<Id>();

    for (Contact con : Trigger.new) {
     
        if (con.Phone != Trigger.oldMap.get(con.Id).Phone) {
           
            accountIds.add(con.AccountId);
              
        }
    }
    
    List<Account> accountsToUpdate = [SELECT Id, Phone FROM Account WHERE Id IN :accountIds];

    for (Account acc : accountsToUpdate) {

        for (Contact con : Trigger.new) {
            
            
            if (con.AccountId == acc.Id && con.Phone != null) {
                acc.Phone = con.Phone;
                break;
            }
        }
    }

    update accountsToUpdate;
}