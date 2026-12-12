function openRazorpay(options) {
    var rzp = new Razorpay({
        key: options.key,
        amount: options.amount,
        name: options.name,
        description: options.description,

        prefill: {
            name: options.customerName,
            email: options.email,
            contact: options.contact
        },

        handler: function (response) {
            options.onSuccess(response.razorpay_payment_id);
        },

        modal: {
            ondismiss: function () {
                options.onFailure("Payment Cancelled");
            }
        }
    });

    rzp.open();
}