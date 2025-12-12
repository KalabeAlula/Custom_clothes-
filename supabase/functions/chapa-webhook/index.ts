import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    const body = await req.json()
    console.log('Chapa webhook received:', body)

    // Verify webhook signature if needed (Chapa specific)
    // const signature = req.headers.get('x-chapa-signature')
    
    const { tx_ref, status, amount, currency, email, first_name, last_name } = body

    if (status === 'success') {
      // Find the order by Chapa transaction reference
      const { data: orderData, error: orderError } = await supabaseClient
        .from('orders')
        .select('*')
        .eq('chapa_tx_ref', tx_ref)
        .single()

      if (orderError || !orderData) {
        console.error('Order not found for tx_ref:', tx_ref)
        return new Response(
          JSON.stringify({ error: 'Order not found' }),
          { 
            status: 404,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' }
          }
        )
      }

      // Update order status
      const { error: updateOrderError } = await supabaseClient
        .from('orders')
        .update({
          status: 'completed',
          payment_status: 'completed'
        })
        .eq('id', orderData.id)

      if (updateOrderError) {
        console.error('Error updating order:', updateOrderError)
        return new Response(
          JSON.stringify({ error: 'Failed to update order' }),
          { 
            status: 500,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' }
          }
        )
      }

      // Create payment record
      const { error: paymentError } = await supabaseClient
        .from('payments')
        .insert({
          user_id: orderData.user_id,
          order_id: orderData.id,
          amount: parseFloat(amount),
          order_number: orderData.id,
          status: 'completed',
          chapa_tx_ref: tx_ref,
          payment_method: 'Chapa',
          created_at: new Date().toISOString()
        })

      if (paymentError) {
        console.error('Error creating payment record:', paymentError)
        // Don't fail the webhook if payment record creation fails
      }

      console.log('Successfully processed Chapa payment for order:', orderData.id)
      
      return new Response(
        JSON.stringify({ success: true, message: 'Payment processed successfully' }),
        { 
          status: 200,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        }
      )
    } else {
      // Handle failed payment
      const { data: orderData } = await supabaseClient
        .from('orders')
        .select('id')
        .eq('chapa_tx_ref', tx_ref)
        .single()

      if (orderData) {
        await supabaseClient
          .from('orders')
          .update({
            status: 'failed',
            payment_status: 'failed'
          })
          .eq('id', orderData.id)
      }

      return new Response(
        JSON.stringify({ success: false, message: 'Payment failed' }),
        { 
          status: 200,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        }
      )
    }

  } catch (error) {
    console.error('Webhook error:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error' }),
      { 
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
  }
})