public with sharing class ProductIntegrationController {

    public class ProductData {
        @AuraEnabled public Integer year;
        @AuraEnabled public Decimal price;
        @AuraEnabled public String cpuModel;
        @AuraEnabled public String hardDiskSize;
    }

    public class ProductResponseWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public Long createdAt;
        @AuraEnabled public ProductData data;
    }

    public class ProductRequestWrapper {
        public String name;
        public ProductData data;
    }

    @AuraEnabled
    public static ProductResponseWrapper createProduct(String requestJson) {

        ProductRequestWrapper requestWrapper =
            (ProductRequestWrapper) JSON.deserialize(
                requestJson,
                ProductRequestWrapper.class
            );

        String requestBody = JSON.serialize(requestWrapper);

        HttpResponse response =
            ProductCalloutService.sendProductRequest(requestBody);

        if (response.getStatusCode() == 200 ||
            response.getStatusCode() == 201) {
system.debug(response.getbody());
            return (ProductResponseWrapper)
                JSON.deserialize(
                    response.getBody(),
                    ProductResponseWrapper.class
                );

        } else {
            throw new AuraHandledException(
                'API Error: ' + response.getBody()
            );
        }
    }
}

