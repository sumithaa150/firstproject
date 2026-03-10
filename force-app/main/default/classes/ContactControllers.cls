public with sharing class ContactControllers {
    public class PaginatedResult {
        @AuraEnabled public List<Contact> records;
        @AuraEnabled public Integer total;
        public PaginatedResult(List<Contact> recs, Integer tot) {
            this.records = recs;
            this.total = tot;
        }
    }

    @AuraEnabled(cacheable=true)
    public static PaginatedResult getContacts(Integer pageSize, Integer pageNumber) {
        if (pageSize == null || pageSize <= 0) pageSize = 20;
        if (pageNumber == null || pageNumber < 1) pageNumber = 1;

        Integer offset = (pageNumber - 1) * pageSize;

       
        List<Contact> pageRecs = [
            SELECT Id, FirstName, LastName, Email
            FROM Contact
            ORDER BY LastName NULLS LAST, FirstName
            LIMIT :pageSize OFFSET :offset
        ];

   
        AggregateResult[] ar = [SELECT COUNT(Id) total FROM Contact];
        Integer totalCount = (Integer) ar[0].get('total');

        return new PaginatedResult(pageRecs, totalCount);
    }
}