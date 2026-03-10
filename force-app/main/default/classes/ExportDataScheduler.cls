public class ExportDataScheduler implements Schedulable {

    public void execute(SchedulableContext SC) {
        
        String exportQuery = 'SELECT Id, Name FROM Account WHERE CreatedDate = LAST_N_DAYS:1';

        
        ExportDataBatch batch = new ExportDataBatch(exportQuery);

       
        Database.executeBatch(batch, 200);
        
    }
}