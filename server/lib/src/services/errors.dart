/// A request the server understands and refuses. The message is in French
/// because the app shows it as is.
class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message, {this.fields});

  const ApiException.unauthorized([this.message = 'Reconnectez-vous.'])
      : status = 401,
        code = 'unauthorized',
        fields = null;

  const ApiException.forbidden(
      [this.message = 'Votre rôle sur ce chantier ne permet pas cette action.'])
      : status = 403,
        code = 'forbidden',
        fields = null;

  /// Also used for sites the person does not belong to, so that an identifier
  /// never confirms that something exists.
  const ApiException.notFound([this.message = 'Élément introuvable.'])
      : status = 404,
        code = 'not_found',
        fields = null;

  const ApiException.invalid(this.message, {this.fields})
      : status = 422,
        code = 'invalid';

  final int status;
  final String code;
  final String message;
  final Map<String, String>? fields;

  @override
  String toString() => 'ApiException($status, $code, $message)';
}
