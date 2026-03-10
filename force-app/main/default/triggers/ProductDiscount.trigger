trigger ProductDiscount on Flipkart_sales__c (before insert) {
List<Flipkart_sales__c> L= trigger.new;
    for(Flipkart_sales__c EP:L){
        EP.Product_price__c*=0.9;
    }
}