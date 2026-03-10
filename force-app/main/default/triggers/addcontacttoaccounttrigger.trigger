trigger addcontacttoaccounttrigger on Account (after insert){
    List<contact> contacts = new list<contact>();
    for (account acct : trigger.new){
            contact c = new contact();
            c.firstname ='hello';
            c.lastname ='world';
            c.accountId = acct.Id;
            contacts.add(c);
}
       
    insert contacts;
}