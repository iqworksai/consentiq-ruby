# frozen_string_literal: true

require_relative 'test_helper'
require 'socket'

class NetHTTPTransportTest < Minitest::Test
  def serve(response)
    server = TCPServer.new('127.0.0.1', 0)
    received = Queue.new
    thread = Thread.new do
      socket = server.accept
      head = +''
      head << socket.gets until head.end_with?("\r\n\r\n")
      length = head[/content-length: (\d+)/i, 1].to_i
      received << [head, socket.read(length)]
      response ? socket.write(response) : sleep(2)
      socket.close
    end
    yield "http://127.0.0.1:#{server.addr[1]}", received
  ensure
    thread&.kill
    server&.close
  end

  def test_sends_a_real_request_and_reads_the_answer
    body = '{"success":true,"consentId":"c1","proofHash":"p1"}'
    response = "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nIdempotent-Replayed: true\r\n" \
               "Content-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
    serve(response) do |base_url, received|
      client = ConsentIQ::Client.new(base_url: base_url, api_key: 'iqk_test', retries: 0)
      result = client.consents.record(token: 't', email: 'a@b.co', items: { 'i1' => true },
                                      idempotency_key: 'order-12345')
      assert_equal 'c1', result.consent_id
      assert result.replayed?
      head, sent = received.pop
      assert_match(%r{\APOST /api/public/collect HTTP/1\.1\r\n}, head)
      assert_match(/^idempotency-key: order-12345\r$/i, head)
      assert_match(/^authorization: Bearer iqk_test\r$/i, head)
      assert_equal 'api', JSON.parse(sent)['mode']
    end
  end

  def test_never_retries_on_its_own
    connection = ConsentIQ::NetHTTPTransport.new.__send__(:connection, URI('https://consent.example.com/'), 5)
    assert_equal 0, connection.max_retries
  end

  def test_refuses_an_answer_over_the_cap
    size = ConsentIQ::NetHTTPTransport::MAX_BODY_BYTES + 1
    response = "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: #{size}\r\n" \
               "Connection: close\r\n\r\n#{'a' * size}"
    serve(response) do |base_url, _|
      client = ConsentIQ::Client.new(base_url: base_url, api_key: 'iqk_test', retries: 2)
      error = assert_raises(ConsentIQ::Error) do
        client.consents.record(token: 't', email: 'a@b.co', items: { 'i1' => true })
      end
      assert_equal 'INVALID_RESPONSE', error.error_code
    end
  end

  def test_an_oversized_error_answer_reports_its_status
    size = ConsentIQ::NetHTTPTransport::MAX_BODY_BYTES + 1
    response = "HTTP/1.1 400 Bad Request\r\nContent-Type: text/plain\r\nContent-Length: #{size}\r\n" \
               "Connection: close\r\n\r\n#{'a' * size}"
    serve(response) do |base_url, _|
      client = ConsentIQ::Client.new(base_url: base_url, api_key: 'iqk_test', retries: 0)
      error = assert_raises(ConsentIQ::Error) do
        client.consents.record(token: 't', email: 'a@b.co', items: { 'i1' => true })
      end
      assert_equal 400, error.status
      assert_equal 'HTTP_ERROR', error.error_code
    end
  end

  def test_a_server_that_never_answers_times_out
    serve(nil) do |base_url, _|
      client = ConsentIQ::Client.new(base_url: base_url, api_key: 'iqk_test', retries: 0, timeout: 0.3)
      error = assert_raises(ConsentIQ::Error) do
        client.consents.record(token: 't', email: 'a@b.co', items: { 'i1' => true })
      end
      assert_equal 'TIMEOUT', error.error_code
      assert error.may_have_succeeded?
    end
  end
end
