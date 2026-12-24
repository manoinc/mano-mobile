// The D6 (billing) GraphQL documents the job payment and payout adapters send.

const _jobPaymentResult = '''
    payment { id purpose jobId amount { amount currency } feeAmount { amount currency } netToWorker { amount currency } method status failureReason }
    nextAction { type redirectUrl }''';

const payJobMutation =
    '''
mutation PayJob(\$jobId: ID!, \$method: PaymentMethodInput!, \$payerEmail: String!, \$termsAccepted: Boolean!) {
  payJob(jobId: \$jobId, method: \$method, payerEmail: \$payerEmail, termsAccepted: \$termsAccepted) {$_jobPaymentResult
  }
}''';

const jobPaymentQuery =
    '''
query JobPayment(\$jobId: ID!) {
  jobPayment(jobId: \$jobId) {$_jobPaymentResult
  }
}''';

const checkoutTermsQuery =
    'query CheckoutTerms { checkoutTerms { label url } }';

const pseBanksQuery = 'query PseBanks { pseBanks { code name } }';

const payoutBanksQuery = 'query PayoutBanks { payoutBanks { code name } }';

const registerPayoutAccountMutation = r'''
mutation RegisterPayoutAccount($input: PayoutAccountInput!) {
  registerPayoutAccount(input: $input) { id type bankCode last4 createdAt }
}''';
