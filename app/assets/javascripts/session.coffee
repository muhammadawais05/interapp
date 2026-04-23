$(document).ready ->
  $(document).on 'click', '#agree_term', (event) ->
    _this = $(this)

    if _this.is(":checked")
      $('#signup-button').prop("disabled", false)
    else
      $('#signup-button').prop("disabled", true)
