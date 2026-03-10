public class AccConCreator {
	@AuraEnabled
	public static void createAccountandContact(String accountName, String contactFirstname, String contactLastname){
		Account Acc= New Account(Name=accountName);
		insert Acc;

		Contact Con= New Contact(FirstName=contactFirstName, Lastname=contactLastname, AccountId=Acc.id);
		insert Con;
	}

}