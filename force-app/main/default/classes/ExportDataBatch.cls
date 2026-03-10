public class ExportDataBatch implements Database.Batchable<SObject> {
 
    public String query;

    public ExportDataBatch(String exportQuery) {
        query = exportQuery;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        List<Account> accountsToExport = new List<Account>();
        for (SObject record : scope) {
            accountsToExport.add((Account)record);
        }

        for (Account acc : accountsToExport) {
            System.debug('Exporting Account: ' + acc.Name);
        }
      
    }

 
    public void finish(Database.BatchableContext BC) {
       
        System.debug('Batch export completed successfully.');
    }
}


/*        String cronExp = '0 0 0 * * ?';  // Runs every night at midnight
        ExportDataScheduler scheduler = new ExportDataScheduler();
        System.schedule('Nightly Data Export', cronExp, scheduler);
*/