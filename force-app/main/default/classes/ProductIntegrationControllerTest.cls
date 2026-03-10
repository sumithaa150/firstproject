@isTest
private class ProductIntegrationControllerTest {

    private class ProductApiMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(201);

            res.setBody('{' +
                '"id":"12345",' +
                '"name":"test product",' +
                '"createdAt":1772528053627,' +
                '"data":{' +
                    '"year":2020,' +
                    '"price":1849.99,' +
                    '"cpuModel":"intel core",' +
                    '"hardDiskSize":"1 TB"' +
                '}' +
            '}');

            return res;
        }
    }

    @isTest
    static void testCreateProductSuccess() {

        Test.setMock(HttpCalloutMock.class, new ProductApiMock());

        String requestJson = '{' +
            '"name":"test product",' +
            '"data":{' +
                '"year":2020,' +
                '"price":1849.99,' +
                '"cpuModel":"intel core",' +
                '"hardDiskSize":"1 TB"' +
            '}' +
        '}';

        Test.startTest();

        ProductIntegrationController.ProductResponseWrapper response =
            ProductIntegrationController.createProduct(requestJson);

        Test.stopTest();

        System.assertEquals('12345', response.id);
        System.assertEquals('test product', response.name);
        System.assertEquals(2020, response.data.year);
        System.assertEquals(1849.99, response.data.price);
        System.assertEquals('intel core', response.data.cpuModel);
        System.assertEquals('1 TB', response.data.hardDiskSize);
    }
}


