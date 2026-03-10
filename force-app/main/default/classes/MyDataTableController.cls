public with sharing class MyDataTableController {
    
    private static final Set<String> ALLOWED_SORT_FIELDS = new Set<String>{
        'Name', 'CreatedDate', 'Stage__c', 'Amount__c'
    };

    @AuraEnabled(cacheable=true)
    public static List<sObject> getRecords(String sortField, String sortDirection, Integer limitSize, Integer offsetNum) {
      
        if (sortField == null) sortField = 'CreatedDate';
        if (sortDirection == null) sortDirection = 'DESC';
        if (limitSize == null) limitSize = 50;
        if (offsetNum == null) offsetNum = 0;

        sortDirection = (sortDirection.toUpperCase() == 'ASC') ? 'ASC' : 'DESC';

    
        if (!ALLOWED_SORT_FIELDS.contains(sortField)) {
  
            sortField = 'CreatedDate';
        }

     
        String soql = 'SELECT Id, Name, CreatedDate, Stage__c, Amount__c FROM Account ' +
                      'ORDER BY ' + sortField + ' ' + sortDirection +
                      ' LIMIT :limitSize OFFSET :offsetNum';
     
        List<sObject> rows = Database.query(soql);
        return rows;
    }
}