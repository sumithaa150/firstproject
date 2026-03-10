trigger CreateContactOnAccountInsert on Account (after insert) {
    List<Contact> contactsToInsert = new List<Contact>();

    for (Account acc : Trigger.new) {
        Contact con = new Contact(
            FirstName = 'triggercontact',
            LastName = 'update',
            AccountId = acc.Id
        );
        contactsToInsert.add(con);
    }

    if (!contactsToInsert.isEmpty()) {
        insert contactsToInsert;
    }
}