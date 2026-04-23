$(document).ready ->
  paymentIndex = 1
  promo_amount = 0

  handleOreintation = (id)->
    if id == "portrait"
      $('#portrait').removeClass('d-none')
      $('#landscape').addClass('d-none')

    else
      $('#landscape').removeClass('d-none')
      $('#portrait').addClass('d-none')

  validateStep1 = ->
    if ['landscape', 'portrait'].indexOf($('input#project-orientation').val()) < 0
      $('#orientation .text-danger').removeClass('d-none')
      false
    else
      $('#orientation .text-danger').addClass('d-none') if !$('#orientation .text-danger').hasClass('d-none')
      handleOreintation($('#project-orientation').val())
      true

  validateStep2 = ->
    if ['option_1', 'option_2'].indexOf($('input#project-template').val()) < 0
      $('#template .text-danger').removeClass('d-none')
      false
    else
      $('#template .text-danger').addClass('d-none') if !$('#template .text-danger').hasClass('d-none')
      true

  validateStep3 = ->
    valid = true
    $('#target input').each (index, input) ->
      valid = false if input.required and ($(input).val() == undefined or $(input).val() == "" or $(input).hasClass('is-invalid'))

    if !valid
      $('#new_project form').addClass("was-validated")
      return false
    else
      $('#new_project form').removeClass("was-validated")
      true

  validateStep4 = ->
    if $('#project_selected_media_giphy_media').is(":checked")
      if $('#project_gif_link').val().length == 0
        $('#media .text-danger').removeClass('d-none')
        false
      else
        $('#media .text-danger').addClass('d-none') if !$('#media .text-danger').hasClass('d-none')
        return true
    if $('#project_video_link').is(":checked")
      if( document.getElementById("formFile").files.length == 0 )
        $('#media .text-danger').removeClass('d-none')
        false
      else
        $('#media .text-danger').addClass('d-none') if !$('#media .text-danger').hasClass('d-none')
        return true

  hideProgress = (event)->
    $('#project-tabs li:nth-child(6) a').tab 'show'
    $('.non-processing').show()
    $('.processing').hide()

  $('#project_name').on 'blur', (event) ->
    return if [undefined, ""].indexOf($('#project_name').val()) > 0

    $('.name-spinner').show()
    $.ajax
      url: if this.form.id == "project-form" then 'check_name.json' else 'projects/check_name.json'
      data:
        name: $('#project_name').val()
      context: document.body
      success: (response) ->
        $('.name-spinner').hide()
        if response.exists
          $('#name-error').removeClass('d-none')
          $('#project_name').addClass('is-invalid')

        else
          $('#name-error').addClass('d-none') if !$('#name-error').hasClass('d-none')
          $('#project_name').removeClass('is-invalid')

  $('.custom-file input').on 'change', (event) ->
    arr = $(event.target).val().split('\\')
    if arr[arr.length - 1] == ""
      $(event.target).parent().find('label').text "Choose file..."
    else
      $(event.target).parent().find('label').text arr[arr.length - 1]

  $('.landscape-image').on 'click', (event) ->
    $(event.target).addClass 'active'
    $('.potrait-image').removeClass 'active'
    $('input#project-orientation').val "landscape"

  $('.potrait-image').on 'click', (event) ->
    $(event.target).addClass 'active'
    $('.landscape-image').removeClass 'active'
    $('input#project-orientation').val "portrait"

  $('.option').on 'click', (event) ->
    $('.option').removeClass 'selected'
    $('.option #image-container').css('background','#EBEBEB')
    $('.option span').removeClass 'focus'
    $(event.currentTarget).addClass 'selected'
    $('.selected #image-container').css('background','#E3EAFE')
    $('.selected span').addClass 'focus'
    $('#project-template').val $(event.currentTarget).prop('id')

    if $(event.currentTarget).prop('id') == "option_2"
      $('#media .option_2').removeClass("d-none")
    else
      $('#media .option_2').addClass("d-none")

  $('#project-tabs a').on 'click', (event) ->
    current_index = parseInt($('#project-tabs li a.active').text())
    event.stopImmediatePropagation() if current_index > 5 #or !eval("validateStep" + current_index + "()")

  $(document).on 'keypress paste', '#promo-code', (e) ->
    $('.promo-input .spinner-border').removeClass('d-none')
    setTimeout ->
      if $('#promo-code').val() == ""
        $('#promo-code').removeClass('is-valid').removeClass('is-invalid')
        $('.promo-input .spinner-border').addClass('d-none')

      else
        $.ajax
          url: '/payments/check_promo.json'
          data:
            promo_code: $('#promo-code').val()
          context: document.body
          success: (response) ->
            $('.promo-input .spinner-border').addClass('d-none')
            $('#promo-code').removeClass('is-valid').removeClass('is-invalid')

            if response.amount == null
              $('#promo-code').addClass('is-invalid')
            else
              promo_amount = response.amount
              $('#promo-code').addClass('is-valid')

    , 1000

  handlePaymentNext = ->
    if paymentIndex == 1 and $('.package-wrap.active').length == 0
      return $('#publish .text-danger').removeClass('d-none')

    else
      $('#publish .text-danger').addClass('d-none')

    $('#payment-' + paymentIndex).addClass('d-none')
    paymentIndex += 1 if paymentIndex < 3
    $('#payment-' + paymentIndex).removeClass('d-none')

    if paymentIndex == 3
      amount = parseInt $('#amount').val()
      current_package = $('.package-wrap.active').prop('id')

      if current_package == "package_1"
        amount += 14.99
      else if current_package == "package_2"
        amount += 39.95
      else if current_package == "package_3"
        amount += 99.95
      else if current_package == "package_4"
        amount += 0.00
      amount -= promo_amount
      amount = Math.round(amount * 100) / 100

      $('#payment-submit-text').text("Pay $" + amount + " Now")

  handlePaymentBack = ->
    $('#payment-' + paymentIndex).addClass('d-none')
    paymentIndex -= 1 if paymentIndex > 1
    $('#payment-' + paymentIndex).removeClass('d-none')

  $('#project-tabs li').on 'click', (event)->
    return if $('#update').length == 0

    if $(this).find('a').attr('id') == 'links-tab'
      $('#update').removeClass('d-none')
      $('#next').addClass('d-none')
    else
      $('#next').removeClass('d-none')
      $('#update').addClass('d-none')

  $('#update').on 'click', ->
    $('#new_project').modal('hide');
    $('#submit-form').click()

  $('#next').on 'click', (event) ->
    current_index = parseInt($('ul.nav-tabs .nav-link.active').text())
    return if current_index < 5 && !eval("validateStep" + current_index + "()")

    $(document).on 'ajax:send', '#project-form', (event) ->
      if current_index == 5
        return
      else
        event.preventDefault()
      return

    if current_index == 4 and $('#update').length > 0
      event.preventDefault();
      $('#update').removeClass('d-none')
      $('#next').addClass('d-none')

    if current_index == 5
      $('.non-processing').hide()
      $('.processing').removeClass('d-none')
      $('#next').addClass('d-none')
      $('#back').addClass('d-none')
      $('#project-form').submit ->
        form = $('#project-form')[0];
        valuesToSubmit = new FormData(form)
        $.ajax
          type: 'POST'
          enctype: 'multipart/form-data'
          url: $(this).attr('action')
          data: valuesToSubmit
          processData: false
          contentType: false
          dataType: 'JSON'
          success: (response) ->
            if $('#update').length > 0
              location.reload()

            if current_index == 5
              [data, status, xhr] = event.detail
              hideProgress(event)
              $('#image-preview').attr('src', response.image_path)
              $('#publish').removeClass('d-none')
              $('#next').addClass('d-none')
              $('#back').addClass('d-none')
            console.log 'success'
            return
          error: (event) ->
            console.log 'error'
            hideProgress(event)

    # else if current_index == 7
    #   handlePaymentNext()

    else if current_index == 6
      window.location.href = "/?payment_message=true"

    else
      $('#project-tabs li:nth-child(' + (current_index + 1) + ') a').tab 'show'


  $('#back').on 'click', (event) ->
    event.preventDefault();
    current_index = parseInt($('ul.nav-tabs .nav-link.active').text())

    if current_index == 5 and $('#update').length > 0
      $('#next').removeClass('d-none')
      $('#update').addClass('d-none')

    if current_index == 6
      $('#publish').addClass('d-none')
      $('#next').removeClass('d-none')

    if current_index == 7 and paymentIndex > 1
      handlePaymentBack()
    else
      $('#project-tabs li:nth-child(' + (current_index - 1) + ') a').tab 'show'

  $('#publish').on 'click', (event) ->
    event.preventDefault();
    window.location.href = '/projects'

  $(document).on 'click', '.uploaded-gallery label', (event) ->
    _this = $(this)
    event.preventDefault()

    remove_ids = $('#project_remove_attachments').val() || []
    remove_ids = remove_ids.concat _this.data().removeId

    $('#project_remove_attachments').val remove_ids
    siblingId = _this.parent(".uploaded-gallery").data().siblingId
    $('#empty-uploaded-' + siblingId).removeClass('d-none')
    _this.parent(".uploaded-gallery").addClass("d-none")

  $(document).on 'click', '#links .form-check-input', (event) ->
    id = $(this).val()
    if id == "social"
      $('#social input').prop('disabled', false)
      $('#custom input').prop('disabled', true)
      urlFormatValidation('#social input')
    else
      $('#social input').prop('disabled', true)
      $('#custom input').prop('disabled', false)
      urlFormatValidation('#custom input')

  $(document).on 'click', '#media .form-check-input1', (event) ->
    id = $(this).val()
    if id == "video_media"
      $('#video_media input').prop('disabled', false)
      $('#giphy_media input').prop('disabled', true)
      $('#audio_media').addClass('d-none')
    else
      $('#video_media input').prop('disabled', true)
      $('#giphy_media input').prop('disabled', false)
      $('#audio_media').removeClass('d-none')

  urlFormatValidation = (eventOriginator) ->
    $(eventOriginator).on 'change', (e)->
        url = $(this).val().toLowerCase();
        validRegexFormat = new RegExp("^(?:(?:https?)://)(?:S+(?::S*)?@)?(?:(?!10(?:.d{1,3}){3})(?!127(?:.d{1,3}){3})(?!169.254(?:.d{1,3}){2})(?!192.168(?:.d{1,3}){2})(?!172.(?:1[6-9]|2d|3[0-1])(?:.d{1,3}){2})(?:[1-9]d?|1dd|2[01]d|22[0-3])(?:.(?:1?d{1,2}|2[0-4]d|25[0-5])){2}(?:.(?:[1-9]d?|1dd|2[0-4]d|25[0-4]))|(?:(?:[a-z\u00a1-\uffff0-9]+-?)*[a-z\u00a1-\uffff0-9]+)(?:.(?:[a-z\u00a1-\uffff0-9]+-?)*[a-z\u00a1-\uffff0-9]+)*(?:.(?:[a-z\u00a1-\uffff]{2,})))(?::d{2,5})?(?:/[^s]*)?$");
        if !validRegexFormat.test(url) && url != "" && $(this).prevAll('span').length == 0
          $(this).before("<span class='help-inline text-danger' id= 'url-error'>Invalid Url Format</span>");
          $(this).css({"border": "2px solid red"});
        else if validRegexFormat.test(url) || url == ""
          $(this).css({"border":'none'})
          $(this).prev('span').remove()

  # update project
  $('#nextedit').on 'click', (event) ->
    current_index = parseInt($('ul.nav-tabs .nav-link.active').text())
    return if current_index < 5 && !eval("validateStep" + current_index + "()")

    $('#project-tabs li:nth-child(' + (current_index + 1) + ') a').tab 'show'

    if current_index == 3
      event.preventDefault();

    if current_index == 4
      event.preventDefault();
      $('#update').removeClass('d-none')
      $('#nextedit').addClass('d-none')
      $('#new_project').on 'hidden.bs.modal', ->
        delayInMilliseconds = 800
        setTimeout (->
          location.reload()
          return
        ), delayInMilliseconds

  $('#backedit').on 'click', (event) ->
    event.preventDefault()
    current_index = parseInt($('ul.nav-tabs .nav-link.active').text())
    $('#nextedit').removeClass('d-none')
    $('#update').addClass('d-none')
    $('#project-tabs li:nth-child(' + (current_index - 1) + ') a').tab 'show'
