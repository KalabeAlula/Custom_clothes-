import 'dart:convert';
import 'package:custom_ware_clothes/model/contact_message.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/services/email_service.dart';
import 'package:custom_ware_clothes/services/nodemailer_service.dart';

class ContactMessageView {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Properties to store last error state
  String? lastErrorMessage;
  bool isRateLimited = false;

  // Create a new contact message in the database
  Future<ContactMessage?> createContactMessage(ContactMessage message) async {
    try {
      // Reset error state
      lastErrorMessage = null;
      isRateLimited = false;

      // Insert the message data into Supabase
      final response =
          await _supabase
              .from('contact_messages')
              .insert({
                'name': message.name,
                'email': message.email,
                'subject': message.subject,
                'message': message.message,
                'created_at': message.createdAt.toIso8601String(),
                'is_read': message.isRead,
              })
              .select()
              .single();

      // Get the created message with its ID
      final savedMessage = ContactMessage.fromJson(response);

      // After saving to Supabase, send email notification using Nodemailer
      final emailResult = await _sendEmailNotification(savedMessage);

      // Store error information if the email sending failed
      if (!emailResult['success']) {
        lastErrorMessage = emailResult['message'];
        isRateLimited = emailResult['rateLimited'] ?? false;

        // If rate limited, we still consider the message submission successful from a database perspective
        if (isRateLimited) {
          return savedMessage;
        }
        return null;
      }

      return savedMessage;
    } catch (e) {
      print('Error creating contact message: $e');
      lastErrorMessage = 'Database error: $e';
      isRateLimited = false;
      return null;
    }
  }

  // Send email notification using Nodemailer (completely separate from Supabase)
  Future<Map<String, dynamic>> _sendEmailNotification(
    ContactMessage message,
  ) async {
    try {
      print(
        'Attempting to send email notification for message ID: ${message.id}',
      );

      // Try to send using NodemailerService first
      final result = await NodemailerService.sendEmail(message: message);

      // Check if NodemailerService was successful
      if (result['success']) {
        print('Email sent successfully via NodemailerService');
        return {
          'success': true,
          'message': 'Email sent successfully',
          'rateLimited': false,
        };
      }

      // Check if rate limited - if so, return the error to the UI to show the user
      if (result['rateLimited']) {
        print('NodemailerService rate limited: ${result['message']}');
        return result;
      }

      print(
        'NodemailerService failed: ${result['message']}, trying EmailService fallback...',
      );

      // If that fails, try the EmailService as fallback
      final fallbackResult = await EmailService.sendEmail(
        name: message.name,
        email: message.email,
        subject: message.subject,
        message: message.message,
      );

      if (fallbackResult['success']) {
        print('Email sent successfully via EmailService fallback');
        return {
          'success': true,
          'message': 'Email sent successfully via fallback method',
          'rateLimited': false,
        };
      } else {
        print('All email sending methods failed');

        // If the fallback is rate limited, pass that through
        if (fallbackResult['rateLimited'] == true) {
          return fallbackResult;
        }

        return {
          'success': false,
          'message':
              fallbackResult['message'] ?? 'All email sending methods failed',
          'rateLimited': false,
        };
      }
    } catch (e) {
      // Just log the error, but don't let it affect the main flow
      print('Exception while sending email notification: $e');
      return {'success': false, 'message': 'Error: $e', 'rateLimited': false};
    }
  }

  // Get all contact messages (for admin panel)
  Future<List<ContactMessage>> getAllContactMessages() async {
    try {
      final response = await _supabase
          .from('contact_messages')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ContactMessage.fromJson(item))
          .toList();
    } catch (e) {
      print('Error fetching contact messages: $e');
      return [];
    }
  }

  // Mark a message as read
  Future<void> markAsRead(String messageId) async {
    try {
      await _supabase
          .from('contact_messages')
          .update({'is_read': true})
          .eq('id', messageId);
    } catch (e) {
      print('Error marking message as read: $e');
    }
  }
}
