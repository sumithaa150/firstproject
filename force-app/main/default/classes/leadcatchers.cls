public class leadcatchers {
	
	@AuraEnabled(cacheable=true)
	public static List<lead> getLeads(){
		return[SELECT Id, Name, Company, Email from Lead];
	}
}