public with sharing class ContactController {
    private static final Integer MAX_SEND_BATCH = 100; // send in batches to avoid huge SingleEmailMessage arrays
    private static final Integer DEFAULT_PAGE_SIZE = 200;
    private static final Integer MAX_PAGE_SIZE = 500;

    // Lightweight DTO for templates
    public class TemplateDTO {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
    }

    // ---------------------------
    // Fetch paged contacts for an Account (server-side pagination)
    // ---------------------------
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts(Id accountId, Integer limitSize, Integer offsetSize, String searchTerm) {
        try {
            if (accountId == null) {
                return new List<Contact>();
            }

            // Object-level access check
            if (!Schema.sObjectType.Contact.isAccessible()) {
                throw new AuraHandledException('Insufficient permission to access Contact.');
            }

            // Normalize paging params
            Integer lim = (limitSize == null || limitSize <= 0) ? DEFAULT_PAGE_SIZE : Math.min(limitSize, MAX_PAGE_SIZE);
            Integer off = (offsetSize == null || offsetSize < 0) ? 0 : offsetSize;

            // Build search pattern safely (bind variables protect against injection)
            String pattern = '%' + (searchTerm == null ? '' : searchTerm) + '%';

            List<Contact> results;
            if (String.isBlank(searchTerm)) {
                results = [
                    SELECT Id, Name, Email, Phone
                    FROM Contact
                    WHERE AccountId = :accountId
                    ORDER BY Name
                    LIMIT :lim
                    OFFSET :off
                ];
            } else {
                results = [
                    SELECT Id, Name, Email, Phone
                    FROM Contact
                    WHERE AccountId = :accountId
                      AND (Name LIKE :pattern OR Email LIKE :pattern)
                    ORDER BY Name
                    LIMIT :lim
                    OFFSET :off
                ];
            }

            return results;
        } catch (Exception ex) {
            // Return a client-friendly message
            throw new AuraHandledException('Failed to fetch contacts: ' + ex.getMessage());
        }
    }

    // ---------------------------
    // Update contacts (used for inline edit save)
    // ---------------------------
    @AuraEnabled
    public static void updateContacts(List<Contact> contactsToUpdate) {
        if (contactsToUpdate == null || contactsToUpdate.isEmpty()) return;

        // Object-level update check
        if (!Schema.sObjectType.Contact.isUpdateable()) {
            throw new AuraHandledException('Update denied on Contact object.');
        }

        // Field-level checks: ensure at least one of the editable fields is updateable
        Boolean phoneUpdateable = Schema.sObjectType.Contact.fields.Phone.isUpdateable();
        Boolean emailUpdateable = Schema.sObjectType.Contact.fields.Email.isUpdateable();
        if (!phoneUpdateable && !emailUpdateable) {
            throw new AuraHandledException('Insufficient field permissions to update Contact Phone/Email.');
        }

        // Build minimal sObjects to update (do not overwrite fields not provided)
        List<Contact> toDb = new List<Contact>();
        for (Contact c : contactsToUpdate) {
            if (c == null || c.Id == null) continue;
            Contact upd = new Contact(Id = c.Id);
            // Only set the field if present in incoming SObject
            if (phoneUpdateable && c.get('Phone') != null) upd.Phone = c.Phone;
            if (emailUpdateable && c.get('Email') != null) upd.Email = c.Email;
            toDb.add(upd);
        }

        if (toDb.isEmpty()) return;

        try {
            update toDb;
        } catch (DmlException dmx) {
            throw new AuraHandledException('Failed to update contacts: ' + dmx.getMessage());
        }
    }

    // ---------------------------
    // Return lightweight list of email templates
    // ---------------------------
    @AuraEnabled(cacheable=true)
    public static List<TemplateDTO> getEmailTemplates() {
        try {
            List<TemplateDTO> out = new List<TemplateDTO>();
            // Adjust WHERE clause to your org's conventions, here we fetch active templates
            for (EmailTemplate t : [SELECT Id, Name FROM EmailTemplate WHERE IsActive = TRUE ORDER BY Name LIMIT 500]) {
                TemplateDTO dto = new TemplateDTO();
                dto.Id = t.Id;
                dto.Name = t.Name;
                out.add(dto);
            }
            return out;
        } catch (Exception ex) {
            throw new AuraHandledException('Failed to load email templates: ' + ex.getMessage());
        }
    }

    // ---------------------------
    // Send bulk email using an Email Template. Batched to MAX_SEND_BATCH.
    // - contactIds: list of Contact Ids (targetObjectIds)
    // - templateId: EmailTemplate Id
    // - saveAsActivity: whether to save as Task (nullable; default true)
    // - whatId: optional related Id (e.g., Account) for template merge fields
    // ---------------------------
    @AuraEnabled
    public static String sendBulkEmail(List<Id> contactIds, Id templateId, Boolean saveAsActivity, Id whatId) {
        if (contactIds == null || contactIds.isEmpty()) {
            throw new AuraHandledException('No contacts selected.');
        }
        if (templateId == null) {
            throw new AuraHandledException('No template selected.');
        }

        // Object-level access check
        if (!Schema.sObjectType.Contact.isAccessible()) {
            throw new AuraHandledException('Insufficient permission to access Contact.');
        }

        try {
            // Get contacts that have an email
            List<Contact> recips = [SELECT Id, Email FROM Contact WHERE Id IN :contactIds AND Email != NULL];

            if (recips.isEmpty()) {
                throw new AuraHandledException('No valid contacts with email found.');
            }

            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
            Integer sentCount = 0;

            for (Contact c : recips) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTargetObjectId(c.Id);         // allow merge fields to resolve for Contact
                mail.setTemplateId(templateId);
                mail.setSaveAsActivity(saveAsActivity == null ? true : saveAsActivity);
                if (whatId != null) {
                    mail.setWhatId(whatId); // optional merge context (e.g., Account Id)
                }
                mails.add(mail);

                if (mails.size() >= MAX_SEND_BATCH) {
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(mails, false);
                    // optionally inspect results for failures; here we count attempted sends
                    sentCount += mails.size();
                    mails.clear();
                }
            }

            // send remaining
            if (!mails.isEmpty()) {
                Messaging.SendEmailResult[] results = Messaging.sendEmail(mails, false);
                sentCount += mails.size();
                mails.clear();
            }

            return 'Sent ' + String.valueOf(sentCount) + ' emails';
        } catch (Exception ex) {
            throw new AuraHandledException('Failed to send emails: ' + ex.getMessage());
        }
    }
}