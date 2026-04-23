$('document').ready ->
  user_package = null

  fromContent = $('#payment-3').html()
  $('#payment-3').html('')
  $('#payment-3').append '<form id="payment-form">' + fromContent + '</from>'

  elements = stripe.elements(
    fonts: [ { cssSrc: 'https://fonts.googleapis.com/css?family=Quicksand' } ]
    locale: window.__exampleLocale)

  elementStyles =
    base:
      color: '#32325D'
      fontWeight: 500
      fontFamily: 'Source Code Pro, Consolas, Menlo, monospace'
      fontSize: '16px'
      fontSmoothing: 'antialiased'
      '::placeholder': color: '#CFD7DF'
      ':-webkit-autofill': color: '#e39f48'
    invalid:
      color: '#E25950'
      '::placeholder': color: '#FFCCA5'

  elementClasses =
    focus: 'focused'
    empty: 'empty'
    invalid: 'invalid'

  cardNumber = elements.create('cardNumber',
    style: elementStyles
    classes: elementClasses)
  cardNumber.mount '#credit-card-number'

  cardExpiry = elements.create('cardExpiry',
    style: elementStyles
    classes: elementClasses)
  cardExpiry.mount '#expiry'

  cardCvc = elements.create('cardCvc',
    style: elementStyles
    classes: elementClasses)
  cardCvc.mount '#card-cvc'

  cardCvc = elements.create('postalCode',
    style: elementStyles
    classes: elementClasses)
  cardCvc.mount '#card-zip'

  registerElements [
    cardNumber
    cardExpiry
    cardCvc
  ], 'example2'

  $('.package-wrap').on 'click', ->
    $('.package-wrap.active').removeClass('active')
    _this = $(this)
    user_package = _this.prop('id')
    _this.addClass('active')
    _this.find('input').prop('checked', true)

  stripeTokenHandler = (token) ->
    form = document.getElementById('payment-3')
    hiddenInput = document.createElement('input')
    hiddenInput.setAttribute 'type', 'hidden'
    hiddenInput.setAttribute 'name', 'stripeToken'
    hiddenInput.setAttribute 'value', token.id
    form.appendChild hiddenInput
    amount = $('#amount').val()
    promo_code = $('#promo-code').val()

    $.ajax '/payments',
      type: 'POST'
      data:
        token: token.id
        package: user_package
        amount: amount
        promo_code: promo_code
        authenticity_token: $('[name="csrf-token"]')[0].content
      success: (data, status, xhr) ->
        window.location.href = "/?payment_message=true"
      error: (jqXhr, textStatus, errorMessage) ->
      complete: ->
        $('#payment-submit').prop('disabled', false)
        $('#payment-submit .spinner-border').addClass('d-none')

  $('#payment-submit').on 'click', (event) ->
    event.preventDefault()
    $('#payment-submit').prop('disabled', true)
    $('#payment-submit .spinner-border').removeClass('d-none')

    stripe.createToken(cardNumber).then (result) ->
      if result.error
        errorElement = document.getElementById('card-errors')
        errorElement.textContent = result.error.message
      else
        stripeTokenHandler result.token
