public class AccountControllers {
@AuraEnabled
    public static Id createAccount(String name, String phone) {
        if (String.isBlank(name)) {
            throw new AuraHandledException('Account Name is required');
        }

        Account acc = new Account(Name = name, Phone = phone);
        insert acc;
        return acc.Id; 
    }
}