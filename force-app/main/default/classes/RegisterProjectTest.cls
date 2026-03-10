@isTest
private class RegisterProjectTest {

    private class RestfulApiMock implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);

            String body = '[';

            for (Integer i = 1; i <= 20; i++) {
                body += '{"id":' + i + ',"name":"Rec ' + i + '"},';
            }

            body = body.removeEnd(',') + ']';

            res.setBody(body);
            return res;
        }
    }

    @isTest
    static void testTriggerAndHandler() {

        Test.setMock(HttpCalloutMock.class, new RestfulApiMock());

        Account acc = new Account(
            Name = 'Test User',
            Rating = 'Hot'
        );

        Test.startTest();
        insert acc;
        Test.stopTest();

        Account updated =
            [SELECT Description FROM Account WHERE Id = :acc.Id];

        System.assert(updated.Description.contains('ID: 1'));
        System.assert(updated.Description.contains('Rec 20'));
    }

    @isTest
    static void testNonHotAccount() {

        Account acc = new Account(
            Name = 'Cold User',
            Rating = 'Cold'
        );

        insert acc;

        Account updated =
            [SELECT Description FROM Account WHERE Id = :acc.Id];

        System.assertEquals(null, updated.Description);
    }
}