
export 'dart:io';

export 'package:dio/dio.dart';
 import 'package:trans_alliance_flutter/services/dio_exceptions.dart';

import '../strings.dart';


class NetworkExceptions {
  static String getDioException(error) {
    String? message;
    if (error is Exception) {
      try {
        if (error is DioError) {
          switch (error.type) {
            case DioErrorType.badCertificate:
              //  message=LocaleKeys.ca
              break;
            case DioErrorType.unknown:
              //  message=LocaleKeys.ca
              break;
            case DioErrorType.cancel:
              break;
            case DioErrorType.connectionTimeout:
              message = Strings.sendTimeout;
              break;

            case DioErrorType.receiveTimeout:
              message = Strings.receiveTimeout;
              break;
            case DioErrorType.badResponse:
              switch (error.response?.statusCode) {
                case 400:
                case 422:
                  if (error.response != null && error.response!.data != null) {
                    return message = error.response!.data['message'];
                  }
                  break;
                case 401:
                                   break;
                case 403:

                  message = Strings.unauthorisedRequest;
                  break;
                case 404:
                  message = Strings.notFound;
                  break;
                case 409:
                  message = Strings.conflict;
                  break;
                case 408:
                  message = Strings.requestCancelled;
                  break;
                case 500:
                  message = Strings.internalServerError;
                  break;
                case 503:
                  message = Strings.serviceUnavailable;
                  break;
                default:
                  message = error.message;
              }
              break;
            case DioErrorType.sendTimeout:
              message = Strings.sendTimeout;
              break;
            case DioErrorType.connectionError:
              //  Get.toNamed(Routes.noInternet);
              // TODO: Handle this case.
              break;
          }
        } else if (error is SocketException) {
          message = Strings.noInternetConnection;
        } else {
          message = Strings.unexpectedError;
        }
        return message!;
      } on FormatException catch (e) {
        return Strings.formatException;
      } catch (_) {
        return Strings.unexpectedError;
      }
    } else {
      if (error.toString().contains("is not a subtype of")) {
        return Strings.unableProcess;
      } else {
        return Strings.unexpectedError;
      }
    }
  }
}
