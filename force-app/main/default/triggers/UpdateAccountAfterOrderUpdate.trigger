trigger UpdateAccountAfterOrderUpdate on Order (after update) {

    Set<Id> accountIdsToUpdate = new Set<Id>();

  // to check whether the  account id or total value is changes
   
    for (Order order : Trigger.new) {
        
        if (order.AccountId != Trigger.oldMap.get(order.Id).AccountId || order.Total_value__c != Trigger.oldMap.get(order.Id).Total_value__c) {
            accountIdsToUpdate.add(order.AccountId);
        }
    }

    // to fetch the account data that is in set and total order value to update
    
    List<Account> accountsToUpdate = [SELECT Id, Total_order_value__c FROM Account WHERE Id IN :accountIdsToUpdate];

    
    for (Account acc : accountsToUpdate) {
        Decimal totalOrderValue = 0;

                List<OrderItem> orderItems = [SELECT TotalPrice , Quantity FROM OrderItem WHERE OrderId IN :accountIdsToUpdate];
// recalculation:
        for (OrderItem item : orderItems) {
            totalOrderValue += item.TotalPrice * item.Quantity;
        }

        //initialization:
        
        acc.Total_order_value__c = totalOrderValue;
    }

    
    update accountsToUpdate;
}