public class LeadUploadController {

    public Blob fileData { get; set; }  
    public String successMessage { get; set; }

    public LeadUploadController() {
        successMessage = '';
    }

    public void handleFileUpload() {
        if (fileData != null) {
          
            List<Lead> leads = parseFile(fileData);
 
            LeadUploadBatch batch = new LeadUploadBatch(leads);
            Database.executeBatch(batch, 200);  
            successMessage = 'Leads uploaded and being processed in the background.';
        } else {
            successMessage = 'No file uploaded.';
        }
    }

   
    public List<Lead> parseFile(Blob file) {
        String fileContent = file.toString();  

        List<Lead> leads = new List<Lead>();
       
        String[] lines = fileContent.split('\n');
 
        for (String line : lines) {
            String[] fields = line.split(',');
            Lead lead = new Lead(FirstName = fields[0], LastName = fields[1], Email = fields[2]);
            leads.add(lead);
        }
        return leads;
    }
}