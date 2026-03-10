public with sharing class RelatedRecordsController {
@AuraEnabled(cacheable=true)
public static List<Contact> getContactsForAccount(Id accountId) {
if (accountId == null) return new List<Contact>();
// Query fields you intend to display
return [
SELECT Id, FirstName, LastName, Title, Email, Phone, MailingCity
FROM Contact
WHERE AccountId = :accountId
ORDER BY LastName NULLS FIRST
LIMIT 500
];
}
}